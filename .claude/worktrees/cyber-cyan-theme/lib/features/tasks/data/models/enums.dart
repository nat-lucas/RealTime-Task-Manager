import 'package:json_annotation/json_annotation.dart';

/// Relative importance of a task.
enum Priority {
  @JsonValue('low')
  low,
  @JsonValue('medium')
  medium,
  @JsonValue('high')
  high,
}

/// Lifecycle state of a task.
enum TaskStatus {
  @JsonValue('todo')
  todo,
  @JsonValue('in_progress')
  inProgress,
  @JsonValue('done')
  done,
}

/// How a recurring task repeats.
enum RecurrenceType {
  @JsonValue('none')
  none,
  @JsonValue('daily')
  daily,
  @JsonValue('weekly')
  weekly,
  @JsonValue('monthly')
  monthly,
  @JsonValue('custom')
  custom,
}

/// Wire value for [Priority], matching the `@JsonValue` annotations.
extension PriorityWire on Priority {
  String get wire => switch (this) {
    Priority.low => 'low',
    Priority.medium => 'medium',
    Priority.high => 'high',
  };

  /// Parses [value] back to a [Priority], defaulting to [Priority.medium].
  static Priority fromWire(String? value) => switch (value) {
    'low' => Priority.low,
    'high' => Priority.high,
    _ => Priority.medium,
  };
}

/// Wire value for [TaskStatus], matching the `@JsonValue` annotations.
extension TaskStatusWire on TaskStatus {
  String get wire => switch (this) {
    TaskStatus.todo => 'todo',
    TaskStatus.inProgress => 'in_progress',
    TaskStatus.done => 'done',
  };

  /// Parses [value] back to a [TaskStatus], defaulting to [TaskStatus.todo].
  static TaskStatus fromWire(String? value) => switch (value) {
    'in_progress' => TaskStatus.inProgress,
    'done' => TaskStatus.done,
    _ => TaskStatus.todo,
  };
}

/// Wire value for [RecurrenceType], matching the `@JsonValue` annotations.
extension RecurrenceTypeWire on RecurrenceType {
  String get wire => switch (this) {
    RecurrenceType.none => 'none',
    RecurrenceType.daily => 'daily',
    RecurrenceType.weekly => 'weekly',
    RecurrenceType.monthly => 'monthly',
    RecurrenceType.custom => 'custom',
  };

  /// Parses [value] back to a [RecurrenceType], defaulting to none.
  static RecurrenceType fromWire(String? value) => switch (value) {
    'daily' => RecurrenceType.daily,
    'weekly' => RecurrenceType.weekly,
    'monthly' => RecurrenceType.monthly,
    'custom' => RecurrenceType.custom,
    _ => RecurrenceType.none,
  };
}
