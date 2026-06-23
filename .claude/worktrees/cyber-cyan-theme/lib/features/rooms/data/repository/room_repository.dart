import '../../../../core/utils/id.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/room_code.dart';
import '../../../tasks/data/local/app_database.dart';
import '../models/activity_event.dart';
import '../models/room.dart';
import '../models/room_member.dart';
import '../remote/room_firestore_source.dart';

/// Persistence keys for the active room in [AppSettings].
const String _kActiveRoomId = 'active_room_id';
const String _kActiveRoomName = 'active_room_name';

/// Wraps [RoomFirestoreSource] and persists the active room in drift.
class RoomRepository {
  RoomRepository({
    required SettingsDao settingsDao,
    RoomFirestoreSource? remote,
    required bool firebaseEnabled,
  }) : _settings = settingsDao,
       _remote = remote,
       _firebaseEnabled = firebaseEnabled && remote != null;

  final SettingsDao _settings;
  final RoomFirestoreSource? _remote;
  final bool _firebaseEnabled;

  /// Whether room (cloud) features are available on this platform.
  bool get isAvailable => _firebaseEnabled;

  /// Loads the persisted active room, or `null` when none is active.
  Future<Room?> loadActiveRoom() async {
    final id = await _settings.getValue(_kActiveRoomId);
    if (id == null || id.isEmpty) return null;
    final name = await _settings.getValue(_kActiveRoomName) ?? '';
    if (_firebaseEnabled) {
      final remote = await _remote!.getRoom(id);
      if (remote != null) return remote;
    }
    return Room(id: id, name: name, createdBy: '', createdAt: DateTime.now());
  }

  Future<void> _persist(Room? room) async {
    await _settings.setValue(_kActiveRoomId, room?.id ?? '');
    await _settings.setValue(_kActiveRoomName, room?.name ?? '');
  }

  /// Creates a room named [name] owned by [uid] and persists it as active.
  Future<Result<Room>> createRoom({
    required String name,
    required String uid,
    required String displayName,
  }) async {
    if (!_firebaseEnabled) return const Err('Cloud rooms unavailable');
    try {
      final room = await _remote!.createRoom(
        roomId: generateRoomCode(),
        name: name,
        uid: uid,
        displayName: displayName,
      );
      await _persist(room);
      return Ok(room);
    } catch (e, s) {
      return Err(e, s);
    }
  }

  /// Joins the room identified by [code] and persists it as active.
  Future<Result<Room>> joinRoom({
    required String code,
    required String uid,
    required String displayName,
  }) async {
    if (!_firebaseEnabled) return const Err('Cloud rooms unavailable');
    try {
      final room = await _remote!.joinRoom(
        roomId: normalizeRoomCode(code),
        uid: uid,
        displayName: displayName,
      );
      if (room == null) return const Err('Room not found');
      await addActivity(
        room.id,
        ActivityEvent(
          id: newId(),
          type: ActivityType.memberJoined,
          actorUid: uid,
          actorName: displayName,
          createdAt: DateTime.now(),
        ),
      );
      await _persist(room);
      return Ok(room);
    } catch (e, s) {
      return Err(e, s);
    }
  }

  /// Leaves [roomId] for [uid] and clears the persisted active room.
  Future<Result<void>> leaveRoom({
    required String roomId,
    required String uid,
  }) async {
    if (!_firebaseEnabled) return const Err('Cloud rooms unavailable');
    try {
      await _remote!.leaveRoom(roomId: roomId, uid: uid);
      await _persist(null);
      return const Ok(null);
    } catch (e, s) {
      return Err(e, s);
    }
  }

  /// Streams the member list for [roomId].
  Stream<List<RoomMember>> watchMembers(String roomId) =>
      _firebaseEnabled ? _remote!.watchMembers(roomId) : const Stream.empty();

  /// Streams the activity feed for [roomId].
  Stream<List<ActivityEvent>> watchActivity(String roomId) =>
      _firebaseEnabled ? _remote!.watchActivity(roomId) : const Stream.empty();

  /// Appends an activity [event] to [roomId]. No-op when cloud is unavailable.
  Future<void> addActivity(String roomId, ActivityEvent event) async {
    if (!_firebaseEnabled) return;
    await _remote!.addActivity(roomId, event);
  }
}
