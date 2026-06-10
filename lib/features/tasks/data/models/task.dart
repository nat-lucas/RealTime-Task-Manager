import 'package:freezed_annotation/freezed_annotation.dart';

part 'task.freezed.dart';
part 'task.g.dart';

/// A single task in the planner.
///
/// JSON keys are intentionally camelCase (not snake_case) so the payload
/// stays byte-compatible with the existing Android (Moshi) clients sharing
/// the same cloud sync bucket.
@freezed
abstract class Task with _$Task {
  const factory Task({
    required String id,
    required String title,
    @Default('') String description,
    @Default('Work') String category,
    @Default('Medium') String priority,
    @Default('Todo') String status,
    int? dueDateMillis,
    required int createdAt,
    required int updatedAt,
    @Default(false) bool isDeleted,
  }) = _Task;

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);
}
