package com.example.model

import androidx.room.Entity
import androidx.room.PrimaryKey
import com.squareup.moshi.JsonClass

@Entity(tableName = "tasks")
@JsonClass(generateAdapter = true)
data class Task(
    @PrimaryKey
    val id: String,
    val title: String,
    val description: String = "",
    val category: String = "Work", // e.g., Work, Personal, Shopping, Health
    val priority: String = "Medium", // Low, Medium, High
    val status: String = "Todo", // Todo, InProgress, Done
    val dueDateMillis: Long? = null,
    val createdAt: Long = System.currentTimeMillis(),
    val updatedAt: Long = System.currentTimeMillis(),
    val isDeleted: Boolean = false
)
