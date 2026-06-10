/// Outcome of a synchronization attempt.
///
/// Mirrors the sealed result type used by the reference Android app so the
/// controller can react with exhaustive `switch` expressions.
sealed class SyncResult {
  const SyncResult();
}

/// The local and cloud stores were merged and pushed successfully.
class SyncSuccess extends SyncResult {
  const SyncSuccess();
}

/// Sync was skipped because the app is in local-only mode.
class SyncLocalOnly extends SyncResult {
  const SyncLocalOnly();
}

/// Sync failed; [message] describes the transport or server error.
class SyncError extends SyncResult {
  const SyncError(this.message);

  /// Human-readable explanation of the failure.
  final String message;
}
