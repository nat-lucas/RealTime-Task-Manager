import 'dart:async';

import '../../../../core/utils/result.dart';
import '../local/app_database.dart';
import '../models/task.dart';
import '../remote/task_firestore_source.dart';

/// Coordinates the Firestore source of truth with the local drift cache.
///
/// Tasks render from drift instantly for fast cold starts, while a Firestore
/// subscription mirrors live changes into drift. When Firestore is unavailable
/// (e.g. Linux), the repository degrades to a local-only store.
class TaskRepository {
  TaskRepository({
    required TaskDao taskDao,
    TaskFirestoreSource? remote,
    required bool firebaseEnabled,
  }) : _dao = taskDao,
       _remote = remote,
       _firebaseEnabled = firebaseEnabled && remote != null;

  final TaskDao _dao;
  final TaskFirestoreSource? _remote;
  final bool _firebaseEnabled;

  TaskScope? _scope;
  StreamSubscription<List<Task>>? _remoteSub;

  /// Whether cloud sync is active for the current scope.
  bool get isSynced => _firebaseEnabled;

  /// Switches the active [scope]. Re-subscribes the Firestore mirror.
  void setScope(TaskScope scope) {
    if (_scope?.key == scope.key && _remoteSub != null) return;
    _scope = scope;
    _remoteSub?.cancel();
    _remoteSub = null;

    if (_firebaseEnabled) {
      _remoteSub = _remote!
          .watchTasks(scope)
          .listen((tasks) => _dao.upsertAll(tasks, scope.key), onError: (_) {});
    }
  }

  /// Streams cached tasks for the active scope (drift-first, mirror-updated).
  ///
  /// Call [setScope] before subscribing.
  Stream<List<Task>> watchTasks() {
    final scope = _scope;
    if (scope == null) {
      return const Stream<List<Task>>.empty();
    }
    return _dao.watchTasks(scope.key);
  }

  /// Local substring search over the active scope.
  Future<List<Task>> search(String query) async {
    final scope = _scope;
    if (scope == null || query.trim().isEmpty) return const <Task>[];
    return _dao.searchTasks(scope.key, query.trim());
  }

  /// Optimistically writes [task] to drift, then Firestore.
  ///
  /// On Firestore failure the caller receives an [Err] and should revert.
  Future<Result<void>> upsert(Task task) async {
    final scope = _scope;
    if (scope == null) return const Err('No active scope');
    await _dao.upsertTask(task, scope.key);
    if (!_firebaseEnabled) return const Ok(null);
    try {
      await _remote!.upsert(scope, task);
      return const Ok(null);
    } catch (e, s) {
      return Err(e, s);
    }
  }

  /// Soft-deletes [task] locally and remotely.
  Future<Result<void>> softDelete(Task task) async {
    final scope = _scope;
    if (scope == null) return const Err('No active scope');
    await _dao.upsertTask(task.copyWith(isDeleted: true), scope.key);
    if (!_firebaseEnabled) return const Ok(null);
    try {
      await _remote!.softDelete(scope, task);
      return const Ok(null);
    } catch (e, s) {
      return Err(e, s);
    }
  }

  /// Persists sort-index [updates] (taskId → sortIndex) locally and remotely.
  Future<Result<void>> reorder(
    Map<String, int> updates,
    List<Task> tasks,
  ) async {
    final scope = _scope;
    if (scope == null) return const Err('No active scope');
    await _dao.upsertAll(tasks, scope.key);
    if (!_firebaseEnabled) return const Ok(null);
    try {
      await _remote!.reorder(scope, updates);
      return const Ok(null);
    } catch (e, s) {
      return Err(e, s);
    }
  }

  /// Cancels the Firestore subscription. Call from the owning controller.
  Future<void> dispose() async {
    await _remoteSub?.cancel();
    _remoteSub = null;
  }
}
