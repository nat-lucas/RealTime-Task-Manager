import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../core/utils/id.dart';
import '../../../core/utils/result.dart';

/// Auth and user-profile access backed by Firebase, with a local fallback.
///
/// When Firebase is unavailable (e.g. Linux), a stable local anonymous id is
/// generated so the rest of the app can operate offline.
class AuthRepository {
  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    required this.firebaseEnabled,
  }) : _auth = auth,
       _firestore = firestore;

  final FirebaseAuth? _auth;
  final FirebaseFirestore? _firestore;

  /// Whether Firebase-backed auth is active on this platform.
  final bool firebaseEnabled;

  final String _localUid = 'local-${newId()}';

  /// Stream of auth-state changes, or a single local user when offline.
  Stream<User?> authStateChanges() =>
      firebaseEnabled ? _auth!.authStateChanges() : const Stream.empty();

  /// The current Firebase user, if any.
  User? get currentUser => firebaseEnabled ? _auth!.currentUser : null;

  /// A stable user id for the session (Firebase uid or local fallback).
  String get uid => currentUser?.uid ?? _localUid;

  /// A human-friendly display name for the current user.
  String get displayName =>
      currentUser?.displayName ?? currentUser?.email ?? 'You';

  /// Ensures a signed-in user exists, signing in anonymously when needed.
  Future<void> ensureSignedIn() async {
    if (!firebaseEnabled) return;
    if (_auth!.currentUser == null) {
      await _auth.signInAnonymously();
    }
    await ensureProfile();
  }

  /// Creates or refreshes the `/users/{uid}` profile document.
  Future<void> ensureProfile() async {
    if (!firebaseEnabled) return;
    final user = _auth!.currentUser;
    if (user == null) return;
    final ref = _firestore!.collection('users').doc(user.uid);
    await ref.set(<String, dynamic>{
      'displayName': user.displayName ?? 'You',
      'createdAt': FieldValue.serverTimestamp(),
      'lastSeenAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Updates the `lastSeenAt` timestamp on the profile.
  Future<void> touchLastSeen() async {
    if (!firebaseEnabled) return;
    final user = _auth!.currentUser;
    if (user == null) return;
    await _firestore!.collection('users').doc(user.uid).set(<String, dynamic>{
      'lastSeenAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Links the current anonymous user to a Google account.
  Future<Result<void>> linkGoogle() async {
    if (!firebaseEnabled) return const Err('Sign-in unavailable');
    try {
      final signIn = GoogleSignIn.instance;
      await signIn.initialize();
      final account = await signIn.authenticate();
      final auth = account.authentication;
      final credential = GoogleAuthProvider.credential(idToken: auth.idToken);
      await _linkOrSignIn(credential);
      await ensureProfile();
      return const Ok(null);
    } catch (e, s) {
      return Err(e, s);
    }
  }

  /// Links the current anonymous user to an Apple account.
  Future<Result<void>> linkApple() async {
    if (!firebaseEnabled) return const Err('Sign-in unavailable');
    try {
      final apple = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final credential = OAuthProvider('apple.com').credential(
        idToken: apple.identityToken,
        accessToken: apple.authorizationCode,
      );
      await _linkOrSignIn(credential);
      await ensureProfile();
      return const Ok(null);
    } catch (e, s) {
      return Err(e, s);
    }
  }

  Future<void> _linkOrSignIn(AuthCredential credential) async {
    final user = _auth!.currentUser;
    if (user != null && user.isAnonymous) {
      try {
        await user.linkWithCredential(credential);
        return;
      } on FirebaseAuthException catch (e) {
        if (e.code != 'credential-already-in-use') rethrow;
      }
    }
    await _auth.signInWithCredential(credential);
  }

  /// Deletes the user's profile data and the auth account.
  Future<Result<void>> deleteAccount() async {
    if (!firebaseEnabled) return const Err('Sign-in unavailable');
    try {
      final user = _auth!.currentUser;
      if (user == null) return const Err('Not signed in');
      await _firestore!.collection('users').doc(user.uid).delete();
      await user.delete();
      return const Ok(null);
    } catch (e, s) {
      return Err(e, s);
    }
  }
}
