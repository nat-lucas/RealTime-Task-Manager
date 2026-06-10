import 'dart:async';

import 'package:get/get.dart';

import '../../../../core/utils/room_code_generator.dart';
import '../../data/models/sync_config.dart';
import '../../data/repository/task_repository.dart';
import '../../domain/sync_result.dart';

class SyncController extends GetxController {
  SyncController(this._repository);
  final TaskRepository _repository;
  static const Duration startupDelay = Duration(seconds: 2);
  static const Duration pollInterval = Duration(seconds: 10);
  static const Duration messageDuration = Duration(seconds: 4);
  final Rx<SyncConfig> syncConfig = const SyncConfig().obs;
  final RxBool isSyncing = false.obs;
  final RxnString syncMessage = RxnString();

  Timer? _pollTimer;
  Timer? _messageTimer;

  @override
  void onInit() {
    super.onInit();
    syncConfig.bindStream(_repository.watchSyncConfig());
    _startPolling();
  }

  @override
  void onClose() {
    _pollTimer?.cancel();
    _messageTimer?.cancel();
    super.onClose();
  }

  void _startPolling() {
    Future<void>.delayed(startupDelay, () {
      if (isClosed) return;
      unawaited(_pollOnce());
      _pollTimer = Timer.periodic(pollInterval, (_) => _pollOnce());
    });
  }

  Future<void> _pollOnce() async {
    final config = syncConfig.value;
    if (config.isSyncEnabled && config.roomCode.isNotEmpty) {
      await _performSync(silent: true);
    }
  }


  Future<void> triggerManualSync() => _performSync(silent: false);
  Future<void> _performSync({required bool silent}) async {
    if (!silent) isSyncing.value = true;
    final result = await _repository.synchronize();
    if (!silent) {
      switch (result) {
        case SyncSuccess():
          _showMessage('Successfully fully synced with cloud Room');
        case SyncError(:final message):
          _showMessage('Sync error: $message');
        case SyncLocalOnly():
          break;
      }
      isSyncing.value = false;
    }
  }


  Future<void> joinSyncRoom(String roomCode) async {
    final cleanCode = roomCode.trim().toUpperCase();
    if (cleanCode.isEmpty) {
      _showMessage('Please enter a valid room identifier');
      return;
    }
    isSyncing.value = true;
    _showMessage('Joining Cloud Room $cleanCode...');
    final result = await _repository.clearLocalAndFetchCloud(cleanCode);
    switch (result) {
      case SyncSuccess():
        _showMessage('Joined room $cleanCode successfully!');
      case SyncError(:final message):
        _showMessage('Failed to join: $message');
      case SyncLocalOnly():
        break;
    }
    isSyncing.value = false;
  }


  Future<void> joinGeneratedRoom() => joinSyncRoom(generateRoomCode());
  Future<void> disconnectFromRoom() async {
    isSyncing.value = true;
    await _repository.disconnectRoom();
    _showMessage('Disconnected from cloud. Switched to secure local mode.');
    isSyncing.value = false;
  }

  void _showMessage(String message) {
    syncMessage.value = message;
    _messageTimer?.cancel();
    _messageTimer = Timer(messageDuration, () {
      if (syncMessage.value == message) {
        syncMessage.value = null;
      }
    });
  }
}
