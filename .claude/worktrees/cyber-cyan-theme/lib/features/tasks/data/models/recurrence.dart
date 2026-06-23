import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';

part 'recurrence.freezed.dart';
part 'recurrence.g.dart';

/// Describes how a task repeats over time.
@freezed
abstract class Recurrence with _$Recurrence {
  const factory Recurrence({
    @Default(RecurrenceType.none) RecurrenceType type,
    @Default(1) int interval,
    DateTime? until,
  }) = _Recurrence;

  /// A convenience constant equivalent to a non-repeating recurrence.
  static const Recurrence none = Recurrence();

  factory Recurrence.fromJson(Map<String, dynamic> json) =>
      _$RecurrenceFromJson(json);
}
