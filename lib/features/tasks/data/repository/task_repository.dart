import 'dart:developer' as developer;

import '../../domain/sync_result.dart';
import '../local/app_database.dart';
import '../models/sync_config.dart';
import '../models/task.dart';
import '../remote/sync_api.dart';

/// Coordinates the local drift store and the cloud sync bucket.
///
/// The merge, join, and disconnect algorithms are ported verbatim from the
/// reference Android repository to stay interoperable with existing clients.
class TaskRepository {
  /// Creates a repository over [db] and [api].
  TaskRepository(this._db, this._api);

  final AppDatabase _db;
  final SyncApi _api;

  static const String _logName = 'orbit.repository';

  /// Streams active (non-deleted) tasks for the UI.
  Stream<List<Task>> watchTasks() => _db.watchActiveTasks();

  /// Streams the current sync configuration.
  Stream<SyncConfig> watchSyncConfig() => _db.watchSyncConfig();

  /// Upserts [task] with a refreshed [Task.updatedAt], then syncs if enabled.
  Future<void> insertTask(Task task) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.upsertTask(task.copyWith(updatedAt: now));
    await _performBackgroundSync();
  }

  /// Upserts [task] with a refreshed [Task.updatedAt], then syncs if enabled.
  Future<void> updateTask(Task task) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.upsertTask(task.copyWith(updatedAt: now));
    await _performBackgroundSync();
  }

  /// Soft-deletes the task with [id] (row retained), then syncs if enabled.
  Future<void> softDeleteTask(String id) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.softDeleteTask(id, now);
    await _performBackgroundSync();
  }

  /// Joins [roomCode]: clears local tasks and adopts the cloud snapshot.
  ///
  /// On 404 the room is brand new: the config is saved and the current local
  /// tasks (including deleted ones) are pushed to initialize it.
  Future<SyncResult> clearLocalAndFetchCloud(String roomCode) async {
    if (roomCode.isEmpty) {
      return const SyncError('Room code cannot be empty');
    }
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final result = await _api.getTasks(roomCode);
      switch (result) {
        case FetchOk(:final tasks):
          await _db.clearAllTasks();
          await _db.upsertTasks(tasks);
          await _db.saveSyncConfig(
            SyncConfig(
              roomCode: roomCode,
              isSyncEnabled: true,
              lastSyncTime: now,
            ),
          );
          return const SyncSuccess();
        case FetchNotFound():
          await _db.saveSyncConfig(
            SyncConfig(
              roomCode: roomCode,
              isSyncEnabled: true,
              lastSyncTime: now,
            ),
          );
          final local = await _db.getAllTasksWithDeleted();
          if (local.isNotEmpty) {
            await _api.saveTasks(roomCode, local);
          }
          return const SyncSuccess();
      }
    } catch (e, s) {
      developer.log(
        'Error joining room',
        name: _logName,
        level: 1000,
        error: e,
        stackTrace: s,
      );
      return SyncError('$e');
    }
  }

  /// Leaves the room without clearing local tasks (offline longevity).
  Future<void> disconnectRoom() async {
    final current = await _db.getSyncConfig();
    await _db.saveSyncConfig(
      current.copyWith(roomCode: '', isSyncEnabled: false, lastSyncTime: 0),
    );
  }

  /// Core sync: merge cloud and local by id, newer-or-equal local wins,
  /// then persist the merged set locally and push it to the cloud.
  ///
  /// Deleted tasks participate in the merge and push so deletions propagate.
  Future<SyncResult> synchronize() async {
    final config = await _db.getSyncConfig();
    if (!config.isSyncEnabled || config.roomCode.isEmpty) {
      return const SyncLocalOnly();
    }
    try {
      final roomCode = config.roomCode;
      final fetch = await _api.getTasks(roomCode);
      final cloudTasks = switch (fetch) {
        FetchOk(:final tasks) => tasks,
        FetchNotFound() => const <Task>[],
      };

      final localTasks = await _db.getAllTasksWithDeleted();
      final merged = mergeTasks(cloudTasks, localTasks);

      await _db.upsertTasks(merged);
      await _api.saveTasks(roomCode, merged);
      await _db.saveSyncConfig(
        config.copyWith(lastSyncTime: DateTime.now().millisecondsSinceEpoch),
      );
      return const SyncSuccess();
    } catch (e, s) {
      developer.log(
        'Conflict synchronization failed',
        name: _logName,
        level: 1000,
        error: e,
        stackTrace: s,
      );
      return SyncError('$e');
    }
  }

  /// Merges [cloudTasks] and [localTasks] keyed by id.
  ///
  /// Cloud entries seed the map; a conflicting local entry overwrites the
  /// cloud one when its [Task.updatedAt] is greater than or equal (local wins
  /// ties). Non-conflicting local entries are added as-is.
  static List<Task> mergeTasks(List<Task> cloudTasks, List<Task> localTasks) {
    final merged = <String, Task>{};
    for (final cloud in cloudTasks) {
      merged[cloud.id] = cloud;
    }
    for (final local in localTasks) {
      final cloud = merged[local.id];
      if (cloud == null || local.updatedAt >= cloud.updatedAt) {
        merged[local.id] = local;
      }
    }
    return merged.values.toList(growable: false);
  }

  Future<void> _performBackgroundSync() async {
    final config = await _db.getSyncConfig();
    if (config.isSyncEnabled && config.roomCode.isNotEmpty) {
      await synchronize();
    }
  }
}
