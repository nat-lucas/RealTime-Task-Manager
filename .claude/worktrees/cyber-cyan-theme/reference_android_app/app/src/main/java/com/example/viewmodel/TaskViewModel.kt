package com.example.viewmodel
import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.example.data.AppDatabase
import com.example.model.SyncConfig
import com.example.model.Task
import com.example.repository.SyncResult
import com.example.repository.TaskRepository
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import java.util.UUID

class TaskViewModel(application: Application) : AndroidViewModel(application) {

    private val db = AppDatabase.getDatabase(application)
    private val repository = TaskRepository(db.taskDao(), db.syncConfigDao())

    // Safe, reactive streams
    val tasks: StateFlow<List<Task>> = repository.allTasksFlow
        .stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(5000),
            initialValue = emptyList()
        )

    val syncConfig: StateFlow<SyncConfig> = repository.syncConfigFlow
        .stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(5000),
            initialValue = SyncConfig()
        )

    private val _isSyncing = MutableStateFlow(false)
    val isSyncing: StateFlow<Boolean> = _isSyncing.asStateFlow()

    private val _syncMessage = MutableStateFlow<String?>(null)
    val syncMessage: StateFlow<String?> = _syncMessage.asStateFlow()

    private var pollingJob: Job? = null

    init {
        // Start automated real-time background synchronization loop
        startSyncPolling()
    }

    private fun startSyncPolling() {
        pollingJob?.cancel()
        pollingJob = viewModelScope.launch {
            // Wait brief buffer to avoid startup race conditions
            delay(2000)
            while (isActive) {
                val currentConfig = syncConfig.value
                if (currentConfig.isSyncEnabled && currentConfig.roomCode.isNotBlank()) {
                    performSync(silent = true)
                }
                delay(10000) // Poll every 10 seconds for real-time responsiveness
            }
        }
    }

    fun triggerManualSync() {
        viewModelScope.launch {
            performSync(silent = false)
        }
    }

    private suspend fun performSync(silent: Boolean) {
        if (!silent) _isSyncing.value = true
        when (val result = repository.synchronize()) {
            is SyncResult.Success -> {
                if (!silent) showTemporaryMessage("Successfully fully synced with cloud Room")
            }
            is SyncResult.Error -> {
                if (!silent) showTemporaryMessage("Sync error: ${result.message}")
            }
            SyncResult.LocalOnly -> {
                // Do nothing when in offline mode
            }
        }
        if (!silent) _isSyncing.value = false
    }

    private fun showTemporaryMessage(msg: String) {
        _syncMessage.value = msg
        viewModelScope.launch {
            delay(4000)
            if (_syncMessage.value == msg) {
                _syncMessage.value = null
            }
        }
    }

    fun clearMessage() {
        _syncMessage.value = null
    }

    // Task Operations
    fun createTask(
        title: String,
        description: String,
        category: String,
        priority: String,
        dueDateMillis: Long? = null
    ) {
        viewModelScope.launch {
            val task = Task(
                id = UUID.randomUUID().toString(),
                title = title.trim(),
                description = description.trim(),
                category = category,
                priority = priority,
                status = "Todo",
                dueDateMillis = dueDateMillis,
                createdAt = System.currentTimeMillis(),
                updatedAt = System.currentTimeMillis()
            )
            repository.insertTask(task)
        }
    }

    fun updateTaskStatus(task: Task, newStatus: String) {
        viewModelScope.launch {
            val updated = task.copy(
                status = newStatus,
                updatedAt = System.currentTimeMillis()
            )
            repository.updateTask(updated)
        }
    }

    fun deleteTask(id: String) {
        viewModelScope.launch {
            repository.softDeleteTask(id)
        }
    }

    // Sync Room Actions
    fun joinSyncRoom(roomCode: String) {
        viewModelScope.launch {
            val cleanCode = roomCode.trim().uppercase()
            if (cleanCode.isBlank()) {
                showTemporaryMessage("Please enter a valid room identifier")
                return@launch
            }
            _isSyncing.value = true
            showTemporaryMessage("Joining Cloud Room $cleanCode...")
            when (val result = repository.clearLocalAndFetchCloud(cleanCode)) {
                is SyncResult.Success -> {
                    showTemporaryMessage("Joined room $cleanCode successfully!")
                }
                is SyncResult.Error -> {
                    showTemporaryMessage("Failed to join: ${result.message}")
                }
                else -> {}
            }
            _isSyncing.value = false
        }
    }

    fun disconnectFromRoom() {
        viewModelScope.launch {
            _isSyncing.value = true
            repository.disconnectRoom()
            showTemporaryMessage("Disconnected from cloud. Switched to secure local mode.")
            _isSyncing.value = false
        }
    }
}
