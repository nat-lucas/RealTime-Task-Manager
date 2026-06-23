import 'dart:async';

import 'package:get/get.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../../data/models/activity_event.dart';
import '../../data/models/room.dart';
import '../../data/models/room_member.dart';
import '../../data/repository/room_repository.dart';

/// Owns the active room, its members, and its activity feed.
class RoomController extends GetxController {
  RoomController({
    required RoomRepository repository,
    required AuthController auth,
    required AnalyticsService analytics,
  }) : _repo = repository,
       _auth = auth,
       _analytics = analytics;

  final RoomRepository _repo;
  final AuthController _auth;
  final AnalyticsService _analytics;

  final Rxn<Room> activeRoom = Rxn<Room>();
  final RxList<RoomMember> members = <RoomMember>[].obs;
  final RxList<ActivityEvent> activity = <ActivityEvent>[].obs;
  final RxBool isBusy = false.obs;

  StreamSubscription<List<RoomMember>>? _membersSub;
  StreamSubscription<List<ActivityEvent>>? _activitySub;

  /// Id of the active room, or `null` for personal scope.
  String? get activeRoomId => activeRoom.value?.id;

  /// Whether cloud rooms are available on this platform.
  bool get isAvailable => _repo.isAvailable;

  @override
  void onInit() {
    super.onInit();
    _restore();
  }

  Future<void> _restore() async {
    final room = await _repo.loadActiveRoom();
    if (room != null) _bind(room);
  }

  void _bind(Room room) {
    activeRoom.value = room;
    _membersSub?.cancel();
    _activitySub?.cancel();
    _membersSub = _repo.watchMembers(room.id).listen((m) => members.value = m);
    _activitySub = _repo
        .watchActivity(room.id)
        .listen((a) => activity.value = a);
  }

  void _unbind() {
    _membersSub?.cancel();
    _activitySub?.cancel();
    _membersSub = null;
    _activitySub = null;
    activeRoom.value = null;
    members.clear();
    activity.clear();
  }

  /// Creates a room named [name] and switches into it.
  Future<bool> createRoom(String name) async {
    isBusy.value = true;
    final result = await _repo.createRoom(
      name: name,
      uid: _auth.uid,
      displayName: _auth.displayName,
    );
    isBusy.value = false;
    return _apply(
      result,
      onOk: () async {
        await _analytics.logRoomCreated();
      },
    );
  }

  /// Joins a room by [code] and switches into it.
  Future<bool> joinRoom(String code) async {
    isBusy.value = true;
    final result = await _repo.joinRoom(
      code: code,
      uid: _auth.uid,
      displayName: _auth.displayName,
    );
    isBusy.value = false;
    return _apply(
      result,
      onOk: () async {
        await _analytics.logRoomJoined();
      },
    );
  }

  /// Leaves the active room and returns to personal scope.
  Future<void> leaveRoom() async {
    final room = activeRoom.value;
    if (room == null) return;
    isBusy.value = true;
    final result = await _repo.leaveRoom(roomId: room.id, uid: _auth.uid);
    isBusy.value = false;
    if (result.isErr) {
      Get.snackbar('Room', '${(result as Err).error}');
      return;
    }
    _unbind();
  }

  /// Appends an activity [event] to the active room, if any.
  Future<void> addActivity(ActivityEvent event) async {
    final room = activeRoom.value;
    if (room == null) return;
    await _repo.addActivity(room.id, event);
  }

  bool _apply(Result<Room> result, {required Future<void> Function() onOk}) {
    switch (result) {
      case Ok<Room>(:final value):
        _bind(value);
        onOk();
        return true;
      case Err<Room>(:final error):
        Get.snackbar('Room', '$error');
        return false;
    }
  }

  @override
  void onClose() {
    _membersSub?.cancel();
    _activitySub?.cancel();
    super.onClose();
  }
}
