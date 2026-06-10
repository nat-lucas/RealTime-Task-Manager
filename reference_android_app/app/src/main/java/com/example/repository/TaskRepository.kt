package com.example.repository

import android.util.Log
import com.example.data.SyncConfigDao
import com.example.data.TaskDao
import com.example.model.SyncConfig
import com.example.model.Task
import com.example.network.RetrofitInstance
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.withContext

sealed class SyncResult {
    object Success : SyncResult()
    object LocalOnly : SyncResult()
    data class Error(val message: String) : SyncResult()
}

class TaskRepository(
    private val taskDao: TaskDao,
    private val syncConfigDao: SyncConfigDao
) {
    companion object {
        private const val TAG = "TaskRepository"
    }

    // Streams only active (non-deleted) tasks for the UI
    val allTasksFlow: Flow<List<Task>> = taskDao.getAllTasksFlow()

    // Streams the sync config, fallback to a local-only default if not present
    val syncConfigFlow: Flow<SyncConfig> = syncConfigDao.getSyncConfigFlow().map { config ->
        config ?: SyncConfig()
    }

    suspend fun insertTask(task: Task) = withContext(Dispatchers.IO) {
        val updatedTask = task.copy(updatedAt = System.currentTimeMillis())
        taskDao.insertTask(updatedTask)
        // Auto trigger sync in background if enabled
        performBackgroundSync()
    }

    suspend fun updateTask(task: Task) = withContext(Dispatchers.IO) {
        val updatedTask = task.copy(updatedAt = System.currentTimeMillis())
        taskDao.insertTask(updatedTask)
        // Auto trigger sync in background if enabled
        performBackgroundSync()
    }

    suspend fun softDeleteTask(id: String) = withContext(Dispatchers.IO) {
        taskDao.softDeleteTask(id, System.currentTimeMillis())
        // Auto trigger sync in background if enabled
        performBackgroundSync()
    }

    suspend fun saveSyncConfig(config: SyncConfig) = withContext(Dispatchers.IO) {
        syncConfigDao.saveSyncConfig(config)
    }

    suspend fun clearLocalAndFetchCloud(roomCode: String): SyncResult = withContext(Dispatchers.IO) {
        try {
            if (roomCode.isBlank()) {
                return@withContext SyncResult.Error("Room code cannot be empty")
            }
            val response = RetrofitInstance.api.getTasks(roomCode)
            if (response.isSuccessful) {
                val cloudTasks = response.body() ?: emptyList()
                taskDao.clearAllTasks()
                taskDao.insertTasks(cloudTasks)
                val newConfig = SyncConfig(roomCode = roomCode, isSyncEnabled = true, lastSyncTime = System.currentTimeMillis())
                syncConfigDao.saveSyncConfig(newConfig)
                SyncResult.Success
            } else if (response.code() == 404) {
                // Brand new room, just save config and keep local tasks
                val newConfig = SyncConfig(roomCode = roomCode, isSyncEnabled = true, lastSyncTime = System.currentTimeMillis())
                syncConfigDao.saveSyncConfig(newConfig)
                // Upload current local tasks to initialize the room
                val currentLocal = taskDao.getAllTasksWithDeleted()
                if (currentLocal.isNotEmpty()) {
                    RetrofitInstance.api.saveTasks(roomCode, currentLocal)
                }
                SyncResult.Success
            } else {
                SyncResult.Error("Fetch failed with code: ${response.code()}")
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error joining room", e)
            SyncResult.Error(e.localizedMessage ?: "Unknown transport error")
        }
    }

    suspend fun disconnectRoom() = withContext(Dispatchers.IO) {
        val current = syncConfigDao.getSyncConfig() ?: SyncConfig()
        syncConfigDao.saveSyncConfig(current.copy(roomCode = "", isSyncEnabled = false, lastSyncTime = 0L))
        // We do NOT clear task table to allow keeping local tasks after disconnection. Offline longevity!
    }

    /**
     * core sync algorithm.
     * Combines cloud and local, merges based on updatedAt, writes back to both.
     */
    suspend fun synchronize(): SyncResult = withContext(Dispatchers.IO) {
        val config = syncConfigDao.getSyncConfig() ?: SyncConfig()
        if (!config.isSyncEnabled || config.roomCode.isBlank()) {
            return@withContext SyncResult.LocalOnly
        }

        try {
            val roomCode = config.roomCode
            val response = RetrofitInstance.api.getTasks(roomCode)
            
            val cloudTasks = when {
                response.isSuccessful -> response.body() ?: emptyList()
                response.code() == 404 -> emptyList() // Room doesn't exist yet on cloud
                else -> return@withContext SyncResult.Error("Fetch error: ${response.code()}")
            }

            val localTasks = taskDao.getAllTasksWithDeleted()

            // Merge algorithms
            val mergedMap = HashMap<String, Task>()
            
            // 1. Add cloud items
            for (cloudTask in cloudTasks) {
                mergedMap[cloudTask.id] = cloudTask
            }

            // 2. Add local items with conflict resolution
            for (localTask in localTasks) {
                val cloudTask = mergedMap[localTask.id]
                if (cloudTask != null) {
                    // Conflict Resolution: newer source wins
                    if (localTask.updatedAt >= cloudTask.updatedAt) {
                        mergedMap[localTask.id] = localTask
                    }
                } else {
                    mergedMap[localTask.id] = localTask
                }
            }

            val mergedList = mergedMap.values.toList()

            // Save to Local DB
            taskDao.insertTasks(mergedList)

            // Push up to Cloud Bucket
            val pushResponse = RetrofitInstance.api.saveTasks(roomCode, mergedList)
            if (pushResponse.isSuccessful) {
                syncConfigDao.saveSyncConfig(config.copy(lastSyncTime = System.currentTimeMillis()))
                SyncResult.Success
            } else {
                SyncResult.Error("Cloud push failed with code: ${pushResponse.code()}")
            }
        } catch (e: Exception) {
            Log.e(TAG, "Conflict synchronization failed", e)
            SyncResult.Error(e.localizedMessage ?: "No internet connection")
        }
    }

    private suspend fun performBackgroundSync() {
        val config = syncConfigDao.getSyncConfig()
        if (config != null && config.isSyncEnabled && config.roomCode.isNotBlank()) {
            synchronize()
        }
    }
}
