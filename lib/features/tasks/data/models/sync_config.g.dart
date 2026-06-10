// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SyncConfig _$SyncConfigFromJson(Map<String, dynamic> json) => _SyncConfig(
  id: json['id'] as String? ?? 'single_config',
  roomCode: json['roomCode'] as String? ?? '',
  lastSyncTime: (json['lastSyncTime'] as num?)?.toInt() ?? 0,
  isSyncEnabled: json['isSyncEnabled'] as bool? ?? false,
);

Map<String, dynamic> _$SyncConfigToJson(_SyncConfig instance) =>
    <String, dynamic>{
      'id': instance.id,
      'roomCode': instance.roomCode,
      'lastSyncTime': instance.lastSyncTime,
      'isSyncEnabled': instance.isSyncEnabled,
    };
