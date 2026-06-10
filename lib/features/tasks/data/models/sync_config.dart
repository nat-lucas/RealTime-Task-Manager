import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_config.freezed.dart';
part 'sync_config.g.dart';

/// Persisted cloud-sync configuration for the single active session.
///
/// An empty [roomCode] together with [isSyncEnabled] `false` represents the
/// offline, local-only mode.
@freezed
abstract class SyncConfig with _$SyncConfig {
  const factory SyncConfig({
    @Default('single_config') String id,
    @Default('') String roomCode,
    @Default(0) int lastSyncTime,
    @Default(false) bool isSyncEnabled,
  }) = _SyncConfig;

  factory SyncConfig.fromJson(Map<String, dynamic> json) =>
      _$SyncConfigFromJson(json);
}
