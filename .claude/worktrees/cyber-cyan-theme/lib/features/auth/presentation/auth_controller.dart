import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../../core/utils/result.dart';
import '../data/auth_repository.dart';

/// Owns auth state and exposes sign-in/linking actions to the UI.
class AuthController extends GetxController {
  AuthController(this._repo);

  final AuthRepository _repo;

  final Rxn<User> user = Rxn<User>();
  StreamSubscription<User?>? _authSub;

  /// Stable session id (Firebase uid or local fallback).
  String get uid => _repo.uid;

  /// Friendly display name for the current user.
  String get displayName => _repo.displayName;

  /// Whether cloud-backed auth is active on this platform.
  bool get firebaseEnabled => _repo.firebaseEnabled;

  @override
  void onInit() {
    super.onInit();
    _authSub = _repo.authStateChanges().listen((u) => user.value = u);
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await _repo.ensureSignedIn();
    user.value = _repo.currentUser;
    await _repo.touchLastSeen();
  }

  /// Links the current account to Google, surfacing a snackbar on failure.
  Future<void> linkGoogle() async => _handle(await _repo.linkGoogle());

  /// Links the current account to Apple, surfacing a snackbar on failure.
  Future<void> linkApple() async => _handle(await _repo.linkApple());

  /// Deletes the account and all associated data.
  Future<void> deleteAccount() async => _handle(await _repo.deleteAccount());

  void _handle(Result<void> result) {
    if (result.isErr) {
      Get.snackbar('Account', '${(result as Err).error}');
    } else {
      user.value = _repo.currentUser;
    }
  }

  @override
  void onClose() {
    _authSub?.cancel();
    super.onClose();
  }
}
