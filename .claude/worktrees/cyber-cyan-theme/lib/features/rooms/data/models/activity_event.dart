import 'package:freezed_annotation/freezed_annotation.dart';

part 'activity_event.freezed.dart';
part 'activity_event.g.dart';

/// Kind of change recorded in a room's activity feed.
enum ActivityType {
  @JsonValue('task_created')
  taskCreated,
  @JsonValue('task_updated')
  taskUpdated,
  @JsonValue('task_completed')
  taskCompleted,
  @JsonValue('task_deleted')
  taskDeleted,
  @JsonValue('member_joined')
  memberJoined,
}

/// A single entry in a room's realtime activity feed.
@freezed
abstract class ActivityEvent with _$ActivityEvent {
  const factory ActivityEvent({
    required String id,
    required ActivityType type,
    required String actorUid,
    @Default('') String actorName,
    String? taskId,
    @Default('') String taskTitle,
    required DateTime createdAt,
  }) = _ActivityEvent;

  factory ActivityEvent.fromJson(Map<String, dynamic> json) =>
      _$ActivityEventFromJson(json);
}
