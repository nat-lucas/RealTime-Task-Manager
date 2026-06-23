import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/utils/id.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../../rooms/data/models/activity_event.dart';
import '../../../rooms/presentation/controllers/room_controller.dart';
import '../../data/models/enums.dart';
import '../../data/models/recurrence.dart';
import '../../data/models/subtask.dart';
import '../../data/models/task.dart';
import '../../data/remote/task_firestore_source.dart';
import '../../data/repository/task_repository.dart';
import '../../domain/recurrence_calculator.dart';

/// Status filter applied to the task list.
enum StatusFilter { all, todo, inProgress, done }

/// Debounce window for the search query.
const Duration _kSearchDebounce = Duration(milliseconds: 280);

/// Drives the home task list: scope binding, filtering, and all task actions.
class TaskController extends GetxController {
  TaskController({
    required TaskRepository repository,
    required AuthController auth,
    required RoomController room,
    required AnalyticsService analytics,
    required NotificationService notifications,
  }) : _repo = repository,
       _auth = auth,
       _room = room,
       _analytics = analytics,
       _notifications = notifications;

  final TaskRepository _repo;
  final AuthController _auth;
  final RoomController _room;
  final AnalyticsService _analytics;
  final NotificationService _notifications;

  final RxList<Task> tasks = <Task>[].obs;
  final RxList<Task> archivedTasks = <Task>[].obs;
  final Rx<StatusFilter> statusFilter = StatusFilter.all.obs;
  final RxString categoryFilter = 'All'.obs;
  final RxString searchQuery = ''.obs;
  final RxList<Task> searchResults = <Task>[].obs;

  StreamSubscription<List<Task>>? _tasksSub;
  Worker? _scopeWorker;
  Timer? _searchDebounce;
  Task? _lastDeleted;

  @override
  void onInit() {
    super.onInit();
    _bindScope();
    _scopeWorker = ever<dynamic>(_room.activeRoom, (_) => _bindScope());
  }

  void _bindScope() {
    final roomId = _room.activeRoomId;
    final scope = roomId != null
        ? TaskScope.room(roomId)
        : TaskScope.personal(_auth.uid);
    _repo.setScope(scope);
    _tasksSub?.cancel();
    _tasksSub = _repo.watchTasks().listen((items) {
      final live = items.where((t) => !t.isDeleted).toList();
      tasks.value = live.where((t) => !t.isArchived).toList();
      archivedTasks.value = live.where((t) => t.isArchived).toList();
    });
  }

  // ---- Derived views -------------------------------------------------------

  /// Tasks after status and category filters are applied.
  List<Task> get filteredTasks {
    return tasks.where((t) {
      final statusOk = switch (statusFilter.value) {
        StatusFilter.all => true,
        StatusFilter.todo => t.status == TaskStatus.todo,
        StatusFilter.inProgress => t.status == TaskStatus.inProgress,
        StatusFilter.done => t.status == TaskStatus.done,
      };
      final categoryOk =
          categoryFilter.value == 'All' || t.category == categoryFilter.value;
      return statusOk && categoryOk;
    }).toList();
  }

  /// Total non-archived, non-deleted task count.
  int get totalCount => tasks.length;

  /// Count of completed tasks.
  int get doneCount => tasks.where((t) => t.status == TaskStatus.done).length;

  /// Count of not-started tasks.
  int get todoCount => tasks.where((t) => t.status == TaskStatus.todo).length;

  /// Count of in-progress tasks.
  int get inProgressCount =>
      tasks.where((t) => t.status == TaskStatus.inProgress).length;

  /// Completion ratio in 0.0–1.0 (0 when empty).
  double get completionRatio => totalCount == 0 ? 0 : doneCount / totalCount;

  // ---- Filters & search ----------------------------------------------------

  /// Sets the active status filter.
  void setStatusFilter(StatusFilter filter) => statusFilter.value = filter;

  /// Sets the active category filter ('All' or a category name).
  void setCategoryFilter(String category) => categoryFilter.value = category;

  /// Updates the debounced search query and refreshes [searchResults].
  void setSearchQuery(String query) {
    searchQuery.value = query;
    _searchDebounce?.cancel();
    if (query.trim().isEmpty) {
      searchResults.clear();
      return;
    }
    _searchDebounce = Timer(_kSearchDebounce, () async {
      searchResults.value = await _repo.search(query);
    });
  }

  // ---- Mutations -----------------------------------------------------------

  /// Creates a new task with the given fields.
  Future<void> createTask({
    required String title,
    String description = '',
    String category = 'Work',
    List<String> tags = const [],
    Priority priority = Priority.medium,
    DateTime? dueDate,
    DateTime? reminderAt,
    Recurrence recurrence = const Recurrence(),
    List<Subtask> subtasks = const [],
  }) async {
    final now = DateTime.now();
    final inRoom = _room.activeRoomId != null;
    final task = Task(
      id: newId(),
      title: title.trim(),
      description: description,
      category: category,
      tags: tags,
      priority: priority,
      recurrence: recurrence,
      subtasks: subtasks,
      dueDate: dueDate,
      reminderAt: reminderAt,
      assignedTo: inRoom ? _auth.uid : null,
      createdBy: _auth.uid,
      lastEditedBy: inRoom ? _auth.uid : null,
      createdAt: now,
      updatedAt: now,
      sortIndex: tasks.length,
    );
    await _write(task);
    await _notifications.scheduleReminder(task);
    await _analytics.logTaskCreated();
    await _emitActivity(ActivityType.taskCreated, task);
  }

  /// Persists edits to [task], rescheduling any reminder.
  Future<void> updateTask(Task task) async {
    final updated = _stamp(task);
    await _write(updated);
    await _notifications.cancel(updated.id);
    await _notifications.scheduleReminder(updated);
    await _emitActivity(ActivityType.taskUpdated, updated);
  }

  /// Toggles completion. Completing a recurring task spawns its next instance.
  Future<void> toggleComplete(Task task) async {
    final now = DateTime.now();
    final completing = task.status != TaskStatus.done;
    final updated = _stamp(
      task.copyWith(
        status: completing ? TaskStatus.done : TaskStatus.todo,
        completedAt: completing ? now : null,
      ),
    );
    await _write(updated);

    if (completing) {
      await _notifications.cancel(updated.id);
      await _analytics.logTaskCompleted();
      await _emitActivity(ActivityType.taskCompleted, updated);
      if (task.recurrence.type != RecurrenceType.none) {
        final next = buildNextInstance(updated);
        if (next != null) {
          final stamped = _stamp(next.copyWith(sortIndex: tasks.length));
          await _write(stamped);
          await _notifications.scheduleReminder(stamped);
        }
      }
    }
  }

  /// Cycles status todo → inProgress → done → todo.
  Future<void> cycleStatus(Task task) async {
    final next = switch (task.status) {
      TaskStatus.todo => TaskStatus.inProgress,
      TaskStatus.inProgress => TaskStatus.done,
      TaskStatus.done => TaskStatus.todo,
    };
    final now = DateTime.now();
    await _write(
      _stamp(
        task.copyWith(
          status: next,
          completedAt: next == TaskStatus.done ? now : null,
        ),
      ),
    );
  }

  /// Archives [task] (hidden from the active list).
  Future<void> archive(Task task) async =>
      _write(_stamp(task.copyWith(isArchived: true)));

  /// Restores [task] from the archive.
  Future<void> unarchive(Task task) async =>
      _write(_stamp(task.copyWith(isArchived: false)));

  /// Soft-deletes [task] with a 5s undo affordance.
  Future<void> deleteWithUndo(Task task) async {
    _lastDeleted = task;
    await _repo.softDelete(task);
    await _notifications.cancel(task.id);
    await _emitActivity(ActivityType.taskDeleted, task);
    Get.snackbar(
      'Task deleted',
      task.title,
      duration: const Duration(seconds: 5),
      mainButton: TextButton(
        onPressed: () async {
          await _write(_stamp(task.copyWith(isDeleted: false)));
          if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
        },
        child: const Text('Undo'),
      ),
    );
  }

  /// Restores the most recently deleted task, if any (for an undo shortcut).
  Future<void> undoLastDelete() async {
    final task = _lastDeleted;
    if (task == null) return;
    _lastDeleted = null;
    await _write(_stamp(task.copyWith(isDeleted: false)));
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
  }

  /// Reorders within the current status, recomputing sort indices.
  Future<void> reorder(int oldIndex, int newIndex) async {
    final view = filteredTasks;
    if (oldIndex < 0 || oldIndex >= view.length) return;
    var target = newIndex;
    if (target > oldIndex) target -= 1;
    final moved = List<Task>.from(view);
    final item = moved.removeAt(oldIndex);
    moved.insert(target, item);

    final updates = <String, int>{};
    final stamped = <Task>[];
    for (var i = 0; i < moved.length; i++) {
      final t = _stamp(moved[i].copyWith(sortIndex: i));
      stamped.add(t);
      updates[t.id] = i;
    }
    await _repo.reorder(updates, stamped);
  }

  /// Adds a subtask titled [title] to [task].
  Future<void> addSubtask(Task task, String title) async {
    final subtask = Subtask(id: newId(), title: title.trim());
    await _write(_stamp(task.copyWith(subtasks: [...task.subtasks, subtask])));
  }

  /// Toggles the done state of the subtask [subtaskId] within [task].
  Future<void> toggleSubtask(Task task, String subtaskId) async {
    final updated = task.subtasks
        .map((s) => s.id == subtaskId ? s.copyWith(isDone: !s.isDone) : s)
        .toList();
    await _write(_stamp(task.copyWith(subtasks: updated)));
  }

  // ---- Internals -----------------------------------------------------------

  Task _stamp(Task task) {
    final inRoom = _room.activeRoomId != null;
    return task.copyWith(
      updatedAt: DateTime.now(),
      lastEditedBy: inRoom ? _auth.uid : task.lastEditedBy,
    );
  }

  Future<void> _write(Task task) async {
    final result = await _repo.upsert(task);
    if (result.isErr) {
      Get.snackbar('Sync error', 'Could not save "${task.title}"');
    }
  }

  Future<void> _emitActivity(ActivityType type, Task task) async {
    if (_room.activeRoomId == null) return;
    await _room.addActivity(
      ActivityEvent(
        id: newId(),
        type: type,
        actorUid: _auth.uid,
        actorName: _auth.displayName,
        taskId: task.id,
        taskTitle: task.title,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    _scopeWorker?.dispose();
    _tasksSub?.cancel();
    _repo.dispose();
    super.onClose();
  }
}
