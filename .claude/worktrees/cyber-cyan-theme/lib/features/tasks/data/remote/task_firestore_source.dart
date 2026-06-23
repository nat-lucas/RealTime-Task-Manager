import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task.dart';
import '../models/task_firestore.dart';

/// Identifies the Firestore collection a [TaskFirestoreSource] targets.
///
/// A `null` [roomId] points at the signed-in user's personal task collection;
/// a non-null one points at a shared room's tasks.
class TaskScope {
  const TaskScope.personal(this.uid) : roomId = null;
  const TaskScope.room(this.roomId) : uid = null;

  final String? uid;
  final String? roomId;

  /// Stable cache key for the local mirror.
  String get key => roomId != null ? 'room:$roomId' : 'personal:$uid';

  bool get isRoom => roomId != null;
}

/// Realtime Firestore access for tasks, scoped to a user or a room.
class TaskFirestoreSource {
  TaskFirestoreSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(TaskScope scope) {
    if (scope.roomId != null) {
      return _firestore
          .collection('rooms')
          .doc(scope.roomId)
          .collection('tasks');
    }
    return _firestore.collection('users').doc(scope.uid).collection('tasks');
  }

  /// Streams live task snapshots for [scope]. No polling — Firestore pushes.
  Stream<List<Task>> watchTasks(TaskScope scope) {
    return _collection(
      scope,
    ).snapshots().map((snap) => snap.docs.map(taskFromFirestore).toList());
  }

  /// One-shot read of all tasks for [scope].
  Future<List<Task>> fetchTasks(TaskScope scope) async {
    final snap = await _collection(scope).get();
    return snap.docs.map(taskFromFirestore).toList();
  }

  /// Creates or overwrites the document for [task] in [scope].
  Future<void> upsert(TaskScope scope, Task task) =>
      _collection(scope).doc(task.id).set(task.toFirestore());

  /// Soft-deletes [task] by flagging `isDeleted`.
  Future<void> softDelete(TaskScope scope, Task task) => _collection(
    scope,
  ).doc(task.id).set(task.copyWith(isDeleted: true).toFirestore());

  /// Applies sort-index [updates] (taskId → sortIndex) in a single batch.
  Future<void> reorder(TaskScope scope, Map<String, int> updates) {
    final batch = _firestore.batch();
    final collection = _collection(scope);
    updates.forEach((taskId, sortIndex) {
      batch.set(collection.doc(taskId), <String, dynamic>{
        'sortIndex': sortIndex,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
    return batch.commit();
  }
}
