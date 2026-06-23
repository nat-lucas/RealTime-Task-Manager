package com.example.model

import androidx.room.Entity
import androidx.room.PrimaryKey

@Entity(tableName = "sync_config")
data class SyncConfig(
    @PrimaryKey
    val id: String = "single_config",
    val roomCode: String = "", // empty means user is in local mode
    val lastSyncTime: Long = 0L,
    val isSyncEnabled: Boolean = false
)
