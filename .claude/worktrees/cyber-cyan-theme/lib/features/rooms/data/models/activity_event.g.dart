// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ActivityEvent _$ActivityEventFromJson(Map<String, dynamic> json) =>
    _ActivityEvent(
      id: json['id'] as String,
      type: $enumDecode(_$ActivityTypeEnumMap, json['type']),
      actorUid: json['actorUid'] as String,
      actorName: json['actorName'] as String? ?? '',
      taskId: json['taskId'] as String?,
      taskTitle: json['taskTitle'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$ActivityEventToJson(_ActivityEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$ActivityTypeEnumMap[instance.type]!,
      'actorUid': instance.actorUid,
      'actorName': instance.actorName,
      'taskId': instance.taskId,
      'taskTitle': instance.taskTitle,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$ActivityTypeEnumMap = {
  ActivityType.taskCreated: 'task_created',
  ActivityType.taskUpdated: 'task_updated',
  ActivityType.taskCompleted: 'task_completed',
  ActivityType.taskDeleted: 'task_deleted',
  ActivityType.memberJoined: 'member_joined',
};
