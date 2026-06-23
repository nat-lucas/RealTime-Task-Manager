import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/activity_event.dart';
import '../models/room.dart';
import '../models/room_member.dart';

/// Realtime Firestore access for rooms, members, and activity feeds.
class RoomFirestoreSource {
  RoomFirestoreSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _rooms =>
      _firestore.collection('rooms');

  /// Creates a room document with [roomId] owned by [uid].
  Future<Room> createRoom({
    required String roomId,
    required String name,
    required String uid,
    required String displayName,
  }) async {
    final now = DateTime.now();
    final roomRef = _rooms.doc(roomId);
    await roomRef.set(<String, dynamic>{
      'name': name,
      'createdBy': uid,
      'createdAt': FieldValue.serverTimestamp(),
      'memberCount': 1,
    });
    await roomRef.collection('members').doc(uid).set(<String, dynamic>{
      'joinedAt': FieldValue.serverTimestamp(),
      'role': 'owner',
      'displayName': displayName,
    });
    return Room(id: roomId, name: name, createdBy: uid, createdAt: now);
  }

  /// Reads a room by [roomId], or `null` when it does not exist.
  Future<Room?> getRoom(String roomId) async {
    final doc = await _rooms.doc(roomId).get();
    if (!doc.exists) return null;
    return _roomFromDoc(doc);
  }

  /// Adds [uid] as a member of [roomId] and increments the member count.
  Future<Room?> joinRoom({
    required String roomId,
    required String uid,
    required String displayName,
  }) async {
    final roomRef = _rooms.doc(roomId);
    final snap = await roomRef.get();
    if (!snap.exists) return null;
    await roomRef.collection('members').doc(uid).set(<String, dynamic>{
      'joinedAt': FieldValue.serverTimestamp(),
      'role': 'member',
      'displayName': displayName,
    });
    await roomRef.update({'memberCount': FieldValue.increment(1)});
    return _roomFromDoc(snap);
  }

  /// Removes [uid] from [roomId] and decrements the member count.
  Future<void> leaveRoom({required String roomId, required String uid}) async {
    final roomRef = _rooms.doc(roomId);
    await roomRef.collection('members').doc(uid).delete();
    await roomRef.update({'memberCount': FieldValue.increment(-1)});
  }

  /// Streams the member list of [roomId].
  Stream<List<RoomMember>> watchMembers(String roomId) {
    return _rooms
        .doc(roomId)
        .collection('members')
        .snapshots()
        .map((snap) => snap.docs.map(_memberFromDoc).toList());
  }

  /// Streams the most recent activity for [roomId], newest first.
  Stream<List<ActivityEvent>> watchActivity(String roomId, {int limit = 50}) {
    return _rooms
        .doc(roomId)
        .collection('activity')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(_activityFromDoc).toList());
  }

  /// Appends an activity [event] to [roomId].
  Future<void> addActivity(String roomId, ActivityEvent event) {
    return _rooms
        .doc(roomId)
        .collection('activity')
        .doc(event.id)
        .set(<String, dynamic>{
          'type': _activityTypeWire(event.type),
          'actorUid': event.actorUid,
          'actorName': event.actorName,
          'taskId': event.taskId,
          'taskTitle': event.taskTitle,
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  Room _roomFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return Room(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      createdBy: (data['createdBy'] as String?) ?? '',
      createdAt: _toDate(data['createdAt']) ?? DateTime.now(),
      memberCount: (data['memberCount'] as num?)?.toInt() ?? 1,
    );
  }

  RoomMember _memberFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return RoomMember(
      uid: doc.id,
      joinedAt: _toDate(data['joinedAt']) ?? DateTime.now(),
      role: data['role'] == 'owner' ? MemberRole.owner : MemberRole.member,
      displayName: (data['displayName'] as String?) ?? '',
    );
  }

  ActivityEvent _activityFromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return ActivityEvent(
      id: doc.id,
      type: _activityTypeFromWire(data['type'] as String?),
      actorUid: (data['actorUid'] as String?) ?? '',
      actorName: (data['actorName'] as String?) ?? '',
      taskId: data['taskId'] as String?,
      taskTitle: (data['taskTitle'] as String?) ?? '',
      createdAt: _toDate(data['createdAt']) ?? DateTime.now(),
    );
  }
}

String _activityTypeWire(ActivityType type) => switch (type) {
  ActivityType.taskCreated => 'task_created',
  ActivityType.taskUpdated => 'task_updated',
  ActivityType.taskCompleted => 'task_completed',
  ActivityType.taskDeleted => 'task_deleted',
  ActivityType.memberJoined => 'member_joined',
};

ActivityType _activityTypeFromWire(String? value) => switch (value) {
  'task_updated' => ActivityType.taskUpdated,
  'task_completed' => ActivityType.taskCompleted,
  'task_deleted' => ActivityType.taskDeleted,
  'member_joined' => ActivityType.memberJoined,
  _ => ActivityType.taskCreated,
};

DateTime? _toDate(Object? value) => switch (value) {
  Timestamp t => t.toDate(),
  DateTime d => d,
  _ => null,
};
