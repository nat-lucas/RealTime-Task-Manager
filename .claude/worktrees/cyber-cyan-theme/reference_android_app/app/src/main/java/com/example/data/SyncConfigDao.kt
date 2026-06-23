package com.example.data

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import com.example.model.SyncConfig
import kotlinx.coroutines.flow.Flow

@Dao
interface SyncConfigDao {
    @Query("SELECT * FROM sync_config WHERE id = 'single_config'")
    fun getSyncConfigFlow(): Flow<SyncConfig?>

    @Query("SELECT * FROM sync_config WHERE id = 'single_config'")
    suspend fun getSyncConfig(): SyncConfig?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun saveSyncConfig(config: SyncConfig)

    @Query("DELETE FROM sync_config")
    suspend fun clearSyncConfig()
}
