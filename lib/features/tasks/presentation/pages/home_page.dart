import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/cosmic_theme.dart';
import '../../data/models/task.dart';
import '../controllers/sync_controller.dart';
import '../controllers/task_controller.dart';
import '../widgets/add_task_dialog.dart';
import '../widgets/app_header.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_bar.dart';
import '../widgets/stats_panel.dart';
import '../widgets/sync_panel.dart';
import '../widgets/task_card.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TaskController _taskController = Get.find();
  final SyncController _syncController = Get.find();

  final RxBool _showSyncPanel = false.obs;
  final RxString _statusFilter = 'All'.obs;
  final RxString _categoryFilter = 'All'.obs;

  @override
  void initState() {
    super.initState();
    _bindMessages();
  }

  void _bindMessages() {
    ever<String?>(_syncController.syncMessage, (message) {
      if (message == null || message.isEmpty) return;
      Get.closeAllSnackbars();
      Get.snackbar(
        'Orbit Sync',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: CosmicColors.darkSurface.withValues(alpha: 0.95),
        colorText: CosmicColors.textHigh,
        borderColor: CosmicColors.tealDark,
        borderWidth: 1,
        margin: const EdgeInsets.all(12),
        duration: SyncController.messageDuration,
      );
    });
  }

  void _openAddDialog() {
    Get.dialog<void>(
      AddTaskDialog(
        onSave: (result) {
          _taskController.createTask(
            title: result.title,
            description: result.description,
            category: result.category,
            priority: result.priority,
          );
          Get.back<void>();
        },
      ),
    );
  }

  void _toggleComplete(Task task) {
    _taskController.updateTaskStatus(
      task,
      task.status == 'Done' ? 'Todo' : 'Done',
    );
  }

  void _cycleStatus(Task task) {
    final next = switch (task.status) {
      'Todo' => 'InProgress',
      'InProgress' => 'Done',
      'Done' => 'Todo',
      _ => 'Todo',
    };
    _taskController.updateTaskStatus(task, next);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: FloatingActionButton(
          key: const Key('add_task_fab'),
          onPressed: _openAddDialog,
          backgroundColor: CosmicColors.tealPrimary,
          foregroundColor: CosmicColors.deepMidnight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          tooltip: 'Add Task',
          child: const Icon(Icons.add, size: 28),
        ),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [CosmicColors.deepMidnight, CosmicColors.darkSurface],
          ),
        ),
        child: CustomPaint(
          painter: _AuraPainter(),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth < 600
                    ? constraints.maxWidth
                    : 600.0;
                return Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: width,
                    height: constraints.maxHeight,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _buildContent(),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Obx(
          () => AppHeader(
            isSyncEnabled: _syncController.syncConfig.value.isSyncEnabled,
            roomCode: _syncController.syncConfig.value.roomCode,
            isSyncing: _syncController.isSyncing.value,
            onTogglePanel: () => _showSyncPanel.toggle(),
            onManualSync: _syncController.triggerManualSync,
          ),
        ),
        Obx(
          () => AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: AnimatedOpacity(
              opacity: _showSyncPanel.value ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: _showSyncPanel.value
                  ? SyncPanel(
                      config: _syncController.syncConfig.value,
                      isSyncing: _syncController.isSyncing.value,
                      onJoin: _syncController.joinSyncRoom,
                      onGenerate: _syncController.joinGeneratedRoom,
                      onDisconnect: _syncController.disconnectFromRoom,
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Obx(() => StatsPanel(tasks: _taskController.tasks.toList())),
        const SizedBox(height: 16),
        Obx(
          () => FilterBar(
            selectedStatus: _statusFilter.value,
            onStatusSelected: (s) => _statusFilter.value = s,
            selectedCategory: _categoryFilter.value,
            onCategorySelected: (c) => _categoryFilter.value = c,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(child: Obx(_buildTaskList)),
      ],
    );
  }

  Widget _buildTaskList() {
    final tasks = _taskController.tasks.toList();
    final status = _statusFilter.value;
    final category = _categoryFilter.value;
    final filtered = tasks
        .where((task) {
          final matchStatus = switch (status) {
            'To Do' => task.status == 'Todo',
            'In Progress' => task.status == 'InProgress',
            'Completed' => task.status == 'Done',
            _ => true,
          };
          final matchCategory = category == 'All' || task.category == category;
          return matchStatus && matchCategory;
        })
        .toList(growable: false);

    if (filtered.isEmpty) {
      return SingleChildScrollView(
        child: EmptyState(
          hasTasksAtAll: tasks.isNotEmpty,
          selectedStatus: status,
          selectedCategory: category,
        ),
      );
    }

    return ListView.separated(
      key: const Key('task_list'),
      padding: const EdgeInsets.only(bottom: 90),
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final task = filtered[index];
        return TaskCard(
          task: task,
          onToggleComplete: () => _toggleComplete(task),
          onCycleStatus: () => _cycleStatus(task),
          onDelete: () => _taskController.deleteTask(task.id),
        );
      },
    );
  }
}


class _AuraPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.8, size.height * 0.1);
    final radius = size.width * 0.7;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          CosmicColors.tealDark.withValues(alpha: 0.25),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _AuraPainter oldDelegate) => false;
}
