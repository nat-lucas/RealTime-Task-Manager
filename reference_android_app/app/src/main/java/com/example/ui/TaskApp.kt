package com.example.ui

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.widget.Toast
import androidx.compose.animation.*
import androidx.compose.animation.core.*
import androidx.compose.foundation.BorderStroke
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material.icons.outlined.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.example.model.SyncConfig
import com.example.model.Task
import com.example.viewmodel.TaskViewModel
import java.text.SimpleDateFormat
import java.util.*

// Brand Color Palette (Cosmic Oceanic)
val CosmicDeepMidnight = Color(0xFF0F121F)
val CosmicDarkSurface = Color(0xFF161A30)
val CosmicTealPrimary = Color(0xFF00FFCC)
val CosmicTealDark = Color(0xFF0B666A)
val CosmicVioletSecondary = Color(0xFF8A2BE2)
val CosmicHighlightAmber = Color(0xFFFFB000)
val CosmicCritCrimson = Color(0xFFFF3B30)
val CosmicCardBorder = Color(0xFF2C324E)
val TextLightHigh = Color(0xFFF3F5F9)
val TextLightMed = Color(0xFFA0A5C0)

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun TaskApp(viewModel: TaskViewModel = viewModel()) {
    val tasks by viewModel.tasks.collectAsStateWithLifecycle()
    val syncConfig by viewModel.syncConfig.collectAsStateWithLifecycle()
    val isSyncing by viewModel.isSyncing.collectAsStateWithLifecycle()
    val syncMessage by viewModel.syncMessage.collectAsStateWithLifecycle()

    val context = LocalContext.current
    var showAddDialog by remember { mutableStateOf(false) }
    var selectedStatusFilter by remember { mutableStateOf("All") }
    var selectedCategoryFilter by remember { mutableStateOf("All") }
    var showSyncPanel by remember { mutableStateOf(false) }

    // Clear sync message automatically on start or if clicked
    LaunchedEffect(syncMessage) {
        syncMessage?.let {
            if (it.isNotBlank()) {
                val toast = Toast.makeText(context, it, Toast.LENGTH_SHORT)
                toast.show()
                viewModel.clearMessage()
            }
        }
    }

    Scaffold(
        modifier = Modifier.fillMaxSize(),
        floatingActionButton = {
            FloatingActionButton(
                onClick = { showAddDialog = true },
                containerColor = CosmicTealPrimary,
                contentColor = CosmicDeepMidnight,
                shape = RoundedCornerShape(16.dp),
                modifier = Modifier
                    .padding(bottom = 8.dp)
                    .testTag("add_task_fab")
            ) {
                Icon(
                    imageVector = Icons.Default.Add,
                    contentDescription = "Add Task",
                    modifier = Modifier.size(28.dp)
                )
            }
        }
    ) { innerPadding ->
        // Premium Atmospheric Gradient Background
        Box(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .background(
                    Brush.verticalGradient(
                        colors = listOf(CosmicDeepMidnight, CosmicDarkSurface)
                    )
                )
                .drawBehind {
                    // Subtle dynamic radial ambient aura at top right
                    drawCircle(
                        brush = Brush.radialGradient(
                            colors = listOf(
                                CosmicTealDark.copy(alpha = 0.25f),
                                Color.Transparent
                            ),
                            center = Offset(size.width * 0.8f, size.height * 0.1f),
                            radius = size.width * 0.7f
                        )
                    )
                }
        ) {
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(horizontal = 16.dp)
            ) {
                // 1. HEADER ZONE
                Spacer(modifier = Modifier.height(16.dp))
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column {
                        Text(
                            text = "Orbit Plan",
                            fontSize = 32.sp,
                            fontWeight = FontWeight.ExtraBold,
                            color = TextLightHigh,
                            letterSpacing = (-0.5).sp,
                            fontFamily = FontFamily.SansSerif
                        )
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            modifier = Modifier.padding(top = 2.dp)
                        ) {
                            // Pulsing Sync Indicator
                            Box(
                                modifier = Modifier
                                    .size(8.dp)
                                    .clip(CircleShape)
                                    .background(
                                        if (syncConfig.isSyncEnabled) CosmicTealPrimary else TextLightMed
                                    )
                            )
                            Spacer(modifier = Modifier.width(6.dp))
                            Text(
                                text = if (syncConfig.isSyncEnabled) "Room: ${syncConfig.roomCode}" else "Local Secured Mode",
                                fontSize = 13.sp,
                                fontWeight = FontWeight.Medium,
                                color = if (syncConfig.isSyncEnabled) CosmicTealPrimary else TextLightMed
                            )
                        }
                    }

                    // Actions Row
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        // Toggle Sync Panel Icon
                        IconButton(
                            onClick = { showSyncPanel = !showSyncPanel },
                            modifier = Modifier
                                .background(
                                    CosmicDarkSurface.copy(alpha = 0.6f),
                                    RoundedCornerShape(12.dp)
                                )
                                .border(1.dp, CosmicCardBorder, RoundedCornerShape(12.dp))
                        ) {
                            Icon(
                                imageVector = if (syncConfig.isSyncEnabled) Icons.Default.CloudDone else Icons.Default.CloudQueue,
                                contentDescription = "Sync Room Settings",
                                tint = if (syncConfig.isSyncEnabled) CosmicTealPrimary else TextLightMed
                            )
                        }
                        
                        Spacer(modifier = Modifier.width(8.dp))

                        // Sync Refresh Icon
                        IconButton(
                            onClick = { viewModel.triggerManualSync() },
                            enabled = syncConfig.isSyncEnabled && !isSyncing,
                            modifier = Modifier
                                .background(
                                    CosmicDarkSurface.copy(alpha = 0.6f),
                                    RoundedCornerShape(12.dp)
                                )
                                .border(1.dp, CosmicCardBorder, RoundedCornerShape(12.dp))
                        ) {
                            if (isSyncing) {
                                CircularProgressIndicator(
                                    modifier = Modifier.size(20.dp),
                                    color = CosmicTealPrimary,
                                    strokeWidth = 2.dp
                                )
                            } else {
                                Icon(
                                    imageVector = Icons.Default.Sync,
                                    contentDescription = "Sync Now",
                                    tint = if (syncConfig.isSyncEnabled) CosmicTealPrimary else TextLightMed.copy(alpha = 0.5f)
                                )
                            }
                        }
                    }
                }

                // 2. COLLAPSIBLE CLOUD SYNC CARD
                AnimatedVisibility(
                    visible = showSyncPanel,
                    enter = expandVertically() + fadeIn(),
                    exit = shrinkVertically() + fadeOut()
                ) {
                    SyncSettingsPanel(
                        config = syncConfig,
                        isSyncing = isSyncing,
                        onJoin = { viewModel.joinSyncRoom(it) },
                        onDisconnect = { viewModel.disconnectFromRoom() }
                    )
                }

                // 3. STATISTICS WIDGET
                Spacer(modifier = Modifier.height(16.dp))
                InteractiveStatsPanel(tasks = tasks)

                // 4. FILTERS BAR
                Spacer(modifier = Modifier.height(16.dp))
                HorizontalFilterBar(
                    selectedStatus = selectedStatusFilter,
                    onStatusSelected = { selectedStatusFilter = it },
                    selectedCategory = selectedCategoryFilter,
                    onCategorySelected = { selectedCategoryFilter = it }
                )

                // 5. TASKS LIST
                Spacer(modifier = Modifier.height(12.dp))
                
                val filteredTasks = tasks.filter { task ->
                    val matchStatus = when (selectedStatusFilter) {
                        "All" -> true
                        "To Do" -> task.status == "Todo"
                        "In Progress" -> task.status == "InProgress"
                        "Completed" -> task.status == "Done"
                        else -> true
                    }
                    val matchCategory = when (selectedCategoryFilter) {
                        "All" -> true
                        else -> task.category == selectedCategoryFilter
                    }
                    matchStatus && matchCategory
                }

                Box(modifier = Modifier.weight(1f)) {
                    if (filteredTasks.isEmpty()) {
                        EmptyStatePlaceholder(
                            hasTasksAtAll = tasks.isNotEmpty(),
                            selectedStatus = selectedStatusFilter,
                            selectedCategory = selectedCategoryFilter
                        )
                    } else {
                        LazyColumn(
                            verticalArrangement = Arrangement.spacedBy(10.dp),
                            contentPadding = PaddingValues(bottom = 90.dp)
                        ) {
                            items(filteredTasks, key = { it.id }) { task ->
                                TaskItemCard(
                                    task = task,
                                    onToggleComplete = {
                                        val next = if (task.status == "Done") "Todo" else "Done"
                                        viewModel.updateTaskStatus(task, next)
                                    },
                                    onCycleStatus = {
                                        val nextStatus = when (task.status) {
                                            "Todo" -> "InProgress"
                                            "InProgress" -> "Done"
                                            "Done" -> "Todo"
                                            else -> "Todo"
                                        }
                                        viewModel.updateTaskStatus(task, nextStatus)
                                    },
                                    onDelete = {
                                        viewModel.deleteTask(task.id)
                                    }
                                )
                            }
                        }
                    }
                }
            }
        }
    }

    // 6. ADD TASK DIALOGUE
    if (showAddDialog) {
        AddTaskDialog(
            onDismiss = { showAddDialog = false },
            onSave = { title, desc, cat, prio, date ->
                viewModel.createTask(title, desc, cat, prio, date)
                showAddDialog = false
            }
        )
    }
}

@Composable
fun SyncSettingsPanel(
    config: SyncConfig,
    isSyncing: Boolean,
    onJoin: (String) -> Unit,
    onDisconnect: () -> Unit
) {
    var roomInput by remember { mutableStateOf("") }
    val context = LocalContext.current

    Card(
        shape = RoundedCornerShape(16.dp),
        colors = CardDefaults.cardColors(containerColor = CosmicDarkSurface),
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 12.dp)
            .border(1.dp, CosmicCardBorder, RoundedCornerShape(16.dp))
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            Text(
                text = "⚡ Cloud Real-time Synchronization",
                fontSize = 16.sp,
                fontWeight = FontWeight.Bold,
                color = CosmicTealPrimary
            )
            Spacer(modifier = Modifier.height(4.dp))
            Text(
                text = "Synchronize planning instantly across all emulators, browsers, or devices typing the same Code.",
                fontSize = 12.sp,
                color = TextLightMed,
                lineHeight = 16.sp
            )
            Spacer(modifier = Modifier.height(14.dp))

            if (!config.isSyncEnabled) {
                // Connect View
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    OutlinedTextField(
                        value = roomInput,
                        onValueChange = { roomInput = it.take(12) },
                        placeholder = { Text("e.g. ALPHA-ROOM", color = TextLightMed.copy(alpha = 0.5f)) },
                        shape = RoundedCornerShape(12.dp),
                        singleLine = true,
                        colors = OutlinedTextFieldDefaults.colors(
                            focusedTextColor = TextLightHigh,
                            unfocusedTextColor = TextLightHigh,
                            focusedBorderColor = CosmicTealPrimary,
                            unfocusedBorderColor = CosmicCardBorder,
                            focusedContainerColor = CosmicDeepMidnight,
                            unfocusedContainerColor = CosmicDeepMidnight
                        ),
                        keyboardOptions = KeyboardOptions(imeAction = ImeAction.Go),
                        modifier = Modifier
                            .weight(1f)
                            .testTag("room_input_field")
                    )

                    Spacer(modifier = Modifier.width(8.dp))

                    Button(
                        onClick = {
                            if (roomInput.isNotBlank()) {
                                onJoin(roomInput)
                            } else {
                                Toast.makeText(context, "Enter a Room Code first", Toast.LENGTH_SHORT).show()
                            }
                        },
                        colors = ButtonDefaults.buttonColors(containerColor = CosmicTealPrimary),
                        shape = RoundedCornerShape(12.dp),
                        enabled = !isSyncing,
                        modifier = Modifier
                            .height(54.dp)
                            .testTag("join_button")
                    ) {
                        Text("Join", color = CosmicDeepMidnight, fontWeight = FontWeight.Bold)
                    }
                }

                Spacer(modifier = Modifier.height(8.dp))

                // Fast Random Generation helper
                OutlinedButton(
                    onClick = {
                        val chars = "ABCDEFGHJKLMNOPQRSTUVWXYZ23456789"
                        val randomRoom = "ORBIT-" + (1..6).map { chars.random() }.joinToString("")
                        onJoin(randomRoom)
                    },
                    border = BorderStroke(1.dp, CosmicTealDark),
                    shape = RoundedCornerShape(12.dp),
                    colors = ButtonDefaults.outlinedButtonColors(contentColor = CosmicTealPrimary),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Icon(imageVector = Icons.Default.Share, contentDescription = null, modifier = Modifier.size(16.dp))
                    Spacer(modifier = Modifier.width(6.dp))
                    Text("Generate New Shared Room Code", fontWeight = FontWeight.SemiBold)
                }
            } else {
                // Logged In View
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column {
                        Text("Active Room Code", fontSize = 11.sp, color = TextLightMed)
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Text(
                                text = config.roomCode,
                                fontSize = 20.sp,
                                fontWeight = FontWeight.ExtraBold,
                                color = TextLightHigh,
                                fontFamily = FontFamily.Monospace
                            )
                            Spacer(modifier = Modifier.width(8.dp))
                            IconButton(
                                onClick = {
                                    val clipboard = context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
                                    val clip = ClipData.newPlainText("Room Code", config.roomCode)
                                    clipboard.setPrimaryClip(clip)
                                    Toast.makeText(context, "Room code copied to clipboard!", Toast.LENGTH_SHORT).show()
                                },
                                modifier = Modifier.size(24.dp)
                            ) {
                                Icon(
                                    imageVector = Icons.Default.ContentCopy,
                                    contentDescription = "Copy code",
                                    tint = CosmicTealPrimary,
                                    modifier = Modifier.size(16.dp)
                                )
                            }
                        }
                    }

                    OutlinedButton(
                        onClick = onDisconnect,
                        shape = RoundedCornerShape(12.dp),
                        border = BorderStroke(1.dp, CosmicCritCrimson.copy(alpha = 0.6f)),
                        colors = ButtonDefaults.outlinedButtonColors(contentColor = CosmicCritCrimson),
                        modifier = Modifier.testTag("disconnect_button")
                    ) {
                        Text("Leave Room", fontWeight = FontWeight.Bold)
                    }
                }

                Spacer(modifier = Modifier.height(8.dp))
                val timeStr = if (config.lastSyncTime > 0) {
                    SimpleDateFormat("hh:mm:ss a", Locale.getDefault()).format(Date(config.lastSyncTime))
                } else "never"
                Text(
                    text = "✓ Live Polling: Connected. Auto-refreshing. Last sync: $timeStr",
                    fontSize = 11.sp,
                    color = CosmicTealPrimary.copy(alpha = 0.8f)
                )
            }
        }
    }
}

@Composable
fun InteractiveStatsPanel(tasks: List<Task>) {
    val total = tasks.size
    val todoCount = tasks.count { it.status == "Todo" }
    val progressCount = tasks.count { it.status == "InProgress" }
    val doneCount = tasks.count { it.status == "Done" }

    val completionRatio = if (total > 0) doneCount.toFloat() / total.toFloat() else 0f
    val animatedProgress by animateFloatAsState(
        targetValue = completionRatio,
        animationSpec = spring(dampingRatio = Spring.DampingRatioMediumBouncy, stiffness = Spring.StiffnessLow)
    )

    Row(
        modifier = Modifier
            .fillMaxWidth()
            .height(110.dp)
    ) {
        // Linear Progress Glow Card
        Card(
            shape = RoundedCornerShape(16.dp),
            colors = CardDefaults.cardColors(containerColor = CosmicDarkSurface),
            modifier = Modifier
                .weight(1.3f)
                .fillMaxHeight()
                .border(1.dp, CosmicCardBorder, RoundedCornerShape(16.dp))
        ) {
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(12.dp),
                verticalArrangement = Arrangement.Center
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(text = "Overall Focus", fontSize = 12.sp, color = TextLightMed, fontWeight = FontWeight.Bold)
                    Text(
                        text = "${(completionRatio * 100).toInt()}% Done",
                        fontSize = 13.sp,
                        color = CosmicTealPrimary,
                        fontWeight = FontWeight.Black
                    )
                }
                Spacer(modifier = Modifier.height(10.dp))
                LinearProgressIndicator(
                    progress = { animatedProgress },
                    color = CosmicTealPrimary,
                    trackColor = CosmicDeepMidnight,
                    strokeCap = StrokeCap.Round,
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(10.dp)
                        .clip(RoundedCornerShape(4.dp))
                )
                Spacer(modifier = Modifier.height(10.dp))
                Text(
                    text = "$doneCount of $total completed tasks",
                    fontSize = 11.sp,
                    color = TextLightMed
                )
            }
        }

        Spacer(modifier = Modifier.width(10.dp))

        // Grid-like summary card of counts
        Card(
            shape = RoundedCornerShape(16.dp),
            colors = CardDefaults.cardColors(containerColor = CosmicDarkSurface),
            modifier = Modifier
                .weight(1f)
                .fillMaxHeight()
                .border(1.dp, CosmicCardBorder, RoundedCornerShape(16.dp))
        ) {
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(10.dp),
                verticalArrangement = Arrangement.SpaceAround
            ) {
                StatMicroRow(label = "To Do", count = todoCount, dotColor = CosmicHighlightAmber)
                StatMicroRow(label = "Progress", count = progressCount, dotColor = CosmicVioletSecondary)
                StatMicroRow(label = "Completed", count = doneCount, dotColor = CosmicTealPrimary)
            }
        }
    }
}

@Composable
fun StatMicroRow(label: String, count: Int, dotColor: Color) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Box(
                modifier = Modifier
                    .size(6.dp)
                    .clip(CircleShape)
                    .background(dotColor)
            )
            Spacer(modifier = Modifier.width(6.dp))
            Text(text = label, fontSize = 11.sp, color = TextLightMed)
        }
        Text(
            text = count.toString(),
            fontSize = 12.sp,
            fontWeight = FontWeight.Bold,
            color = TextLightHigh
        )
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun HorizontalFilterBar(
    selectedStatus: String,
    onStatusSelected: (String) -> Unit,
    selectedCategory: String,
    onCategorySelected: (String) -> Unit
) {
    Column {
        // Status Filters
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            listOf("All", "To Do", "In Progress", "Completed").forEach { status ->
                val isSelected = selectedStatus == status
                val tag = when (status) {
                    "All" -> "filter_all"
                    "To Do" -> "filter_todo"
                    "In Progress" -> "filter_inprogress"
                    "Completed" -> "filter_done"
                    else -> "filter_tab_$status"
                }

                Box(
                    modifier = Modifier
                        .weight(1f)
                        .clip(RoundedCornerShape(12.dp))
                        .background(if (isSelected) CosmicTealPrimary else CosmicDarkSurface)
                        .border(1.dp, if (isSelected) CosmicTealPrimary else CosmicCardBorder, RoundedCornerShape(12.dp))
                        .clickable { onStatusSelected(status) }
                        .padding(vertical = 10.dp)
                        .testTag(tag),
                    contentAlignment = Alignment.Center
                ) {
                    Text(
                        text = status,
                        fontSize = 11.sp,
                        fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium,
                        color = if (isSelected) CosmicDeepMidnight else TextLightMed,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis
                    )
                }
            }
        }

        Spacer(modifier = Modifier.height(10.dp))

        // Category Filter Chips Carousel
        FlowRow(
            horizontalArrangement = Arrangement.spacedBy(6.dp),
            verticalArrangement = Arrangement.spacedBy(6.dp),
            modifier = Modifier.fillMaxWidth()
        ) {
            val categories = listOf("All", "Work", "Personal", "Health", "Leisure", "Ideas")
            categories.forEach { category ->
                val isSelected = selectedCategory == category
                Box(
                    modifier = Modifier
                        .clip(RoundedCornerShape(20.dp))
                        .background(if (isSelected) CosmicVioletSecondary else CosmicDarkSurface.copy(alpha = 0.5f))
                        .border(1.dp, if (isSelected) CosmicVioletSecondary else CosmicCardBorder, RoundedCornerShape(20.dp))
                        .clickable { onCategorySelected(category) }
                        .padding(horizontal = 14.dp, vertical = 6.dp),
                    contentAlignment = Alignment.Center
                ) {
                    Text(
                        text = category,
                        fontSize = 11.sp,
                        fontWeight = FontWeight.SemiBold,
                        color = if (isSelected) Color.White else TextLightMed
                    )
                }
            }
        }
    }
}

@Composable
fun TaskItemCard(
    task: Task,
    onToggleComplete: () -> Unit,
    onCycleStatus: () -> Unit,
    onDelete: () -> Unit
) {
    val isDone = task.status == "Done"
    val swipeOffset by animateFloatAsState(targetValue = 0f)

    Card(
        shape = RoundedCornerShape(16.dp),
        colors = CardDefaults.cardColors(
            containerColor = if (isDone) CosmicDarkSurface.copy(alpha = 0.5f) else CosmicDarkSurface
        ),
        modifier = Modifier
            .fillMaxWidth()
            .offset(x = swipeOffset.dp)
            .border(
                1.dp,
                if (isDone) CosmicCardBorder.copy(alpha = 0.4f) else CosmicCardBorder,
                RoundedCornerShape(16.dp)
            )
            .testTag("task_item_card_${task.id}")
    ) {
        Column(modifier = Modifier.padding(14.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.Top
            ) {
                // Interactive Status Radio/Check icon
                IconButton(
                    onClick = onToggleComplete,
                    modifier = Modifier.size(28.dp)
                ) {
                    Icon(
                        imageVector = if (isDone) Icons.Default.CheckCircle else Icons.Outlined.RadioButtonUnchecked,
                        contentDescription = "Toggle completion",
                        tint = if (isDone) CosmicTealPrimary else TextLightMed,
                        modifier = Modifier.size(24.dp)
                    )
                }

                Spacer(modifier = Modifier.width(10.dp))

                // Metadata Core
                Column(modifier = Modifier.weight(1f)) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        // Category pill
                        Box(
                            modifier = Modifier
                                .clip(RoundedCornerShape(6.dp))
                                .background(CosmicDeepMidnight)
                                .padding(horizontal = 8.dp, vertical = 2.dp)
                        ) {
                            Text(
                                text = task.category.uppercase(),
                                fontSize = 9.sp,
                                fontWeight = FontWeight.Bold,
                                color = getCategoryColor(task.category),
                                letterSpacing = 0.5.sp
                            )
                        }

                        // Priority Indicator Glow
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Box(
                                modifier = Modifier
                                    .size(6.dp)
                                    .clip(CircleShape)
                                    .background(getPriorityColor(task.priority))
                            )
                            Spacer(modifier = Modifier.width(4.dp))
                            Text(
                                text = task.priority + " Prio",
                                fontSize = 10.sp,
                                color = TextLightMed,
                                fontWeight = FontWeight.Medium
                            )
                        }
                    }

                    Spacer(modifier = Modifier.height(4.dp))

                    Text(
                        text = task.title,
                        fontSize = 16.sp,
                        fontWeight = FontWeight.Bold,
                        color = if (isDone) TextLightMed else TextLightHigh,
                        textDecoration = if (isDone) TextDecoration.LineThrough else TextDecoration.None,
                        maxLines = 2,
                        overflow = TextOverflow.Ellipsis
                    )

                    if (task.description.isNotBlank()) {
                        Spacer(modifier = Modifier.height(3.dp))
                        Text(
                            text = task.description,
                            fontSize = 12.sp,
                            color = TextLightMed.copy(alpha = 0.8f),
                            maxLines = 2,
                            overflow = TextOverflow.Ellipsis
                        )
                    }

                    // Bottom info label (optional date + state flag)
                    if (task.dueDateMillis != null || task.status != "Todo") {
                        Spacer(modifier = Modifier.height(8.dp))
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(10.dp)
                        ) {
                            task.dueDateMillis?.let {
                                val dateStr = SimpleDateFormat("MMM d, yyyy", Locale.getDefault()).format(Date(it))
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Icon(
                                        imageVector = Icons.Default.Info,
                                        contentDescription = null,
                                        tint = CosmicHighlightAmber,
                                        modifier = Modifier.size(11.dp)
                                    )
                                    Spacer(modifier = Modifier.width(3.dp))
                                    Text(text = "Due $dateStr", fontSize = 10.sp, color = CosmicHighlightAmber)
                                }
                            }

                            // Interactive Status Switcher label
                            Box(
                                modifier = Modifier
                                    .clip(RoundedCornerShape(4.dp))
                                    .background(getStatusBgColor(task.status))
                                    .clickable { onCycleStatus() }
                                    .padding(horizontal = 6.dp, vertical = 1.dp)
                            ) {
                                Text(
                                    text = when (task.status) {
                                        "Todo" -> "TODO ➔"
                                        "InProgress" -> "IN PROGRESS ➔"
                                        "Done" -> "DONE ✓"
                                        else -> task.status
                                    },
                                    fontSize = 9.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = getStatusTextColor(task.status)
                                )
                            }
                        }
                    }
                }

                Spacer(modifier = Modifier.width(6.dp))

                // Delete Action Button with safe spacing wrapper
                IconButton(
                    onClick = onDelete,
                    modifier = Modifier.size(34.dp)
                ) {
                    Icon(
                        imageVector = Icons.Default.Delete,
                        contentDescription = "Delete task",
                        tint = CosmicCritCrimson.copy(alpha = 0.7f),
                        modifier = Modifier.size(18.dp)
                    )
                }
            }
        }
    }
}

@Composable
fun EmptyStatePlaceholder(
    hasTasksAtAll: Boolean,
    selectedStatus: String,
    selectedCategory: String
) {
    Card(
        shape = RoundedCornerShape(20.dp),
        colors = CardDefaults.cardColors(containerColor = CosmicDarkSurface.copy(alpha = 0.4f)),
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 32.dp)
            .border(1.dp, CosmicCardBorder.copy(alpha = 0.5f), RoundedCornerShape(20.dp))
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(32.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center
        ) {
            Icon(
                imageVector = if (hasTasksAtAll) Icons.Default.FilterList else Icons.Default.List,
                contentDescription = null,
                tint = CosmicTealDark,
                modifier = Modifier.size(54.dp)
            )
            Spacer(modifier = Modifier.height(16.dp))
            Text(
                text = if (hasTasksAtAll) "No Matching Tasks" else "Celestial Silence",
                fontSize = 16.sp,
                fontWeight = FontWeight.Bold,
                color = TextLightHigh,
                textAlign = TextAlign.Center
            )
            Spacer(modifier = Modifier.height(6.dp))
            Text(
                text = if (hasTasksAtAll) {
                    "No task matches the active filter constraints ($selectedStatus / Category: $selectedCategory). Try resetting parameters."
                } else {
                    "Your orbit planner is clean and free. Tap the floating button (+) or connect to a sync room to load collaborative checklists!"
                },
                fontSize = 12.sp,
                color = TextLightMed,
                textAlign = TextAlign.Center,
                lineHeight = 18.sp
            )
        }
    }
}

@Composable
fun AddTaskDialog(
    onDismiss: () -> Unit,
    onSave: (title: String, desc: String, category: String, priority: String, dateMillis: Long?) -> Unit
) {
    var title by remember { mutableStateOf("") }
    var desc by remember { mutableStateOf("") }
    var selectedCategory by remember { mutableStateOf("Work") }
    var selectedPriority by remember { mutableStateOf("Medium") }
    
    val context = LocalContext.current

    val categories = listOf("Work", "Personal", "Health", "Leisure", "Ideas")
    val priorities = listOf("Low", "Medium", "High")

    Dialog(onDismissRequest = onDismiss) {
        Card(
            shape = RoundedCornerShape(24.dp),
            colors = CardDefaults.cardColors(containerColor = CosmicDarkSurface),
            modifier = Modifier
                .fillMaxWidth()
                .border(1.dp, CosmicCardBorder, RoundedCornerShape(24.dp))
        ) {
            Column(
                modifier = Modifier
                    .padding(20.dp)
                    .fillMaxWidth()
            ) {
                Text(
                    text = "✧ Create New Task",
                    fontSize = 20.sp,
                    fontWeight = FontWeight.Bold,
                    color = CosmicTealPrimary
                )
                
                Spacer(modifier = Modifier.height(16.dp))

                // Title Input
                OutlinedTextField(
                    value = title,
                    onValueChange = { title = it },
                    label = { Text("Task Title", color = TextLightMed) },
                    singleLine = true,
                    shape = RoundedCornerShape(12.dp),
                    colors = OutlinedTextFieldDefaults.colors(
                        focusedTextColor = TextLightHigh,
                        unfocusedTextColor = TextLightHigh,
                        focusedBorderColor = CosmicTealPrimary,
                        unfocusedBorderColor = CosmicCardBorder,
                        focusedContainerColor = CosmicDeepMidnight,
                        unfocusedContainerColor = CosmicDeepMidnight
                    ),
                    modifier = Modifier
                        .fillMaxWidth()
                        .testTag("task_title_input")
                )

                Spacer(modifier = Modifier.height(12.dp))

                // Description Input
                OutlinedTextField(
                    value = desc,
                    onValueChange = { desc = it },
                    label = { Text("Short Description / URL", color = TextLightMed) },
                    maxLines = 3,
                    shape = RoundedCornerShape(12.dp),
                    colors = OutlinedTextFieldDefaults.colors(
                        focusedTextColor = TextLightHigh,
                        unfocusedTextColor = TextLightHigh,
                        focusedBorderColor = CosmicTealPrimary,
                        unfocusedBorderColor = CosmicCardBorder,
                        focusedContainerColor = CosmicDeepMidnight,
                        unfocusedContainerColor = CosmicDeepMidnight
                    ),
                    modifier = Modifier
                        .fillMaxWidth()
                        .testTag("task_desc_input")
                )

                Spacer(modifier = Modifier.height(14.dp))

                // Category Selection Header
                Text(text = "Category", fontSize = 11.sp, fontWeight = FontWeight.SemiBold, color = TextLightMed)
                Spacer(modifier = Modifier.height(6.dp))
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    categories.forEach { cat ->
                        val isSel = selectedCategory == cat
                        Box(
                            modifier = Modifier
                                .weight(1f)
                                .clip(RoundedCornerShape(10.dp))
                                .background(if (isSel) CosmicVioletSecondary else CosmicDeepMidnight)
                                .border(1.dp, if (isSel) CosmicVioletSecondary else CosmicCardBorder, RoundedCornerShape(10.dp))
                                .clickable { selectedCategory = cat }
                                .padding(vertical = 8.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Text(
                                text = cat,
                                fontSize = 10.sp,
                                fontWeight = FontWeight.Bold,
                                color = if (isSel) Color.White else TextLightMed,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis
                            )
                        }
                    }
                }

                Spacer(modifier = Modifier.height(14.dp))

                // Priority Row selection
                Text(text = "Priority Level", fontSize = 11.sp, fontWeight = FontWeight.SemiBold, color = TextLightMed)
                Spacer(modifier = Modifier.height(6.dp))
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    priorities.forEach { prio ->
                        val isSel = selectedPriority == prio
                        Box(
                            modifier = Modifier
                                .weight(1f)
                                .clip(RoundedCornerShape(10.dp))
                                .background(if (isSel) getPriorityColor(prio) else CosmicDeepMidnight)
                                .border(1.dp, if (isSel) getPriorityColor(prio) else CosmicCardBorder, RoundedCornerShape(10.dp))
                                .clickable { selectedPriority = prio }
                                .padding(vertical = 10.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Text(
                                text = prio,
                                fontSize = 11.sp,
                                fontWeight = FontWeight.Black,
                                color = if (isSel) CosmicDeepMidnight else TextLightMed
                            )
                        }
                    }
                }

                Spacer(modifier = Modifier.height(24.dp))

                // Dialog Buttons Row
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.End,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    TextButton(
                        onClick = onDismiss,
                        colors = ButtonDefaults.textButtonColors(contentColor = TextLightMed)
                    ) {
                        Text("Cancel", fontWeight = FontWeight.SemiBold)
                    }
                    
                    Spacer(modifier = Modifier.width(12.dp))

                    Button(
                        onClick = {
                            if (title.trim().isBlank()) {
                                Toast.makeText(context, "Please write a title", Toast.LENGTH_SHORT).show()
                            } else {
                                onSave(title, desc, selectedCategory, selectedPriority, null)
                            }
                        },
                        colors = ButtonDefaults.buttonColors(containerColor = CosmicTealPrimary),
                        shape = RoundedCornerShape(12.dp),
                        modifier = Modifier.testTag("submit_button")
                    ) {
                        Text(
                            text = "Save Orbit Plan",
                            color = CosmicDeepMidnight,
                            fontWeight = FontWeight.Bold
                        )
                    }
                }
            }
        }
    }
}

// Color Utility Mappings
fun getCategoryColor(category: String): Color {
    return when (category) {
        "Work" -> CosmicTealPrimary
        "Personal" -> Color(0xFF90CAF9) // Light blue
        "Health" -> Color(0xFFA5D6A7) // Light emerald
        "Leisure" -> Color(0xFFFFF59D) // Light yellow
        "Ideas" -> Color(0xFFEF9A9A) // Light pink/coral
        else -> TextLightMed
    }
}

fun getPriorityColor(priority: String): Color {
    return when (priority) {
        "Low" -> TextLightMed
        "Medium" -> Color(0xFFD0BCFF) // Cosmic Purp
        "High" -> CosmicHighlightAmber
        else -> TextLightMed
    }
}

fun getStatusBgColor(status: String): Color {
    return when (status) {
        "Todo" -> CosmicHighlightAmber.copy(alpha = 0.15f)
        "InProgress" -> CosmicVioletSecondary.copy(alpha = 0.25f)
        "Done" -> CosmicTealPrimary.copy(alpha = 0.15f)
        else -> Color.Transparent
    }
}

fun getStatusTextColor(status: String): Color {
    return when (status) {
        "Todo" -> CosmicHighlightAmber
        "InProgress" -> Color(0xFFD0BCFF)
        "Done" -> CosmicTealPrimary
        else -> TextLightMed
    }
}
