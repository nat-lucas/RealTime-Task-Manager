import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';
import 'recurrence.dart';
import 'subtask.dart';

part 'task.freezed.dart';
part 'task.g.dart';

/// The core, framework-agnostic task entity.
///
/// This model carries no Firestore or drift types; mapping to those layers
/// lives in dedicated files so the domain stays pure and unit-testable.
@freezed
abstract class Task with _$Task {
  const factory Task({
    required String id,
    required String title,
    @Default('') String description,
    @Default('Work') String category,
    @Default(<String>[]) List<String> tags,
    @Default(Priority.medium) Priority priority,
    @Default(TaskStatus.todo) TaskStatus status,
    DateTime? dueDate,
    DateTime? reminderAt,
    @Default(Recurrence()) Recurrence recurrence,
    @Default(<Subtask>[]) List<Subtask> subtasks,
    String? assignedTo,
    required String createdBy,
    String? lastEditedBy,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? completedAt,
    @Default(false) bool isArchived,
    @Default(false) bool isDeleted,
    @Default(0) int sortIndex,
  }) = _Task;

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);
}
