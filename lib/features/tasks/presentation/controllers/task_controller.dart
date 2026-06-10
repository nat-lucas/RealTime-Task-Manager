import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/task.dart';
import '../../data/repository/task_repository.dart';

/// Reactive state holder for task CRUD operations.
///
/// Exposes the active task list as an observable that mirrors the local
/// database stream.
class TaskController extends GetxController {
  /// Creates a controller backed by [_repository].
  TaskController(this._repository);

  final TaskRepository _repository;
  final Uuid _uuid = const Uuid();

  /// Active (non-deleted) tasks, newest first.
  final RxList<Task> tasks = <Task>[].obs;

  @override
  void onInit() {
    super.onInit();
    tasks.bindStream(_repository.watchTasks());
  }

  /// Creates a new `Todo` task with trimmed [title] and [description].
  Future<void> createTask({
    required String title,
    required String description,
    required String category,
    required String priority,
    int? dueDateMillis,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final task = Task(
      id: _uuid.v4(),
      title: title.trim(),
      description: description.trim(),
      category: category,
      priority: priority,
      status: 'Todo',
      dueDateMillis: dueDateMillis,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.insertTask(task);
  }

  /// Updates [task] to [newStatus] and refreshes its timestamp.
  Future<void> updateTaskStatus(Task task, String newStatus) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _repository.updateTask(
      task.copyWith(status: newStatus, updatedAt: now),
    );
  }

  /// Soft-deletes the task identified by [id].
  Future<void> deleteTask(String id) => _repository.softDeleteTask(id);
}
