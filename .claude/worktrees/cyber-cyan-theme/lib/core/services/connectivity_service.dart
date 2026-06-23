import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

/// Minimal online/offline signal derived from Firestore snapshot metadata.
///
/// No connectivity package is used: a tiny metadata listener flips [online]
/// based on whether reads are served from cache. On platforms without
/// Firestore it reports online (local-only mode is always "available").
class ConnectivityService {
  ConnectivityService({FirebaseFirestore? firestore, required this.enabled})
    : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  /// Whether a Firestore-backed signal is available on this platform.
  final bool enabled;

  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;
  bool _online = true;

  /// Latest known connectivity state.
  bool get online => _online;

  /// Broadcasts connectivity changes.
  Stream<bool> get onlineChanges => _controller.stream;

  /// Starts listening. Safe to call once during app start.
  void start() {
    if (!enabled || _firestore == null || _sub != null) return;
    _sub = _firestore
        .collection('_meta')
        .doc('heartbeat')
        .snapshots(includeMetadataChanges: true)
        .listen((snap) {
          final isOnline = !snap.metadata.isFromCache;
          if (isOnline != _online) {
            _online = isOnline;
            _controller.add(isOnline);
          }
        }, onError: (_) {});
  }

  /// Cancels the listener and closes the stream.
  Future<void> dispose() async {
    await _sub?.cancel();
    await _controller.close();
  }
}
