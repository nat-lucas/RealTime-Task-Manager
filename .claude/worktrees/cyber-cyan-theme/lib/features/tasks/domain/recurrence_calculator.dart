import '../../../core/utils/id.dart';
import '../data/models/enums.dart';
import '../data/models/subtask.dart';
import '../data/models/task.dart';

/// Computes the next due date for a recurring [task].
///
/// The advance is measured from [from] (or the task's current due date, or now)
/// according to the recurrence type and interval. Returns `null` for
/// non-recurring tasks or when the next occurrence would fall after
/// `recurrence.until`.
DateTime? nextOccurrence(Task task, {DateTime? from}) {
  final recurrence = task.recurrence;
  if (recurrence.type == RecurrenceType.none) return null;

  final base = from ?? task.dueDate ?? DateTime.now();
  final interval = recurrence.interval < 1 ? 1 : recurrence.interval;
  final next = _advance(base, recurrence.type, interval);

  final until = recurrence.until;
  if (until != null && next.isAfter(until)) return null;
  return next;
}

DateTime _advance(DateTime base, RecurrenceType type, int interval) =>
    switch (type) {
      RecurrenceType.daily => base.add(Duration(days: interval)),
      RecurrenceType.weekly => base.add(Duration(days: interval * 7)),
      RecurrenceType.custom => base.add(Duration(days: interval)),
      RecurrenceType.monthly => _addMonths(base, interval),
      RecurrenceType.none => base,
    };

/// Adds [months] to [date], clamping the day to the target month's length.
DateTime _addMonths(DateTime date, int months) {
  final totalMonths = date.month - 1 + months;
  final year = date.year + totalMonths ~/ 12;
  final month = totalMonths % 12 + 1;
  final lastDay = DateUtilsLite.daysInMonth(year, month);
  final day = date.day < lastDay ? date.day : lastDay;
  return DateTime(
    year,
    month,
    day,
    date.hour,
    date.minute,
    date.second,
    date.millisecond,
  );
}

/// Builds the next fresh instance of a completed recurring [done] task.
///
/// Returns `null` when there is no further occurrence. The new instance gets a
/// new id, advanced due/reminder dates, a reset `todo` status, cleared
/// subtask completion, and no `completedAt`.
Task? buildNextInstance(Task done) {
  final next = nextOccurrence(done, from: done.dueDate);
  if (next == null) return null;

  final shift = (done.dueDate != null)
      ? next.difference(done.dueDate!)
      : Duration.zero;
  final reminderAt = (done.reminderAt != null && shift != Duration.zero)
      ? done.reminderAt!.add(shift)
      : done.reminderAt;

  final now = DateTime.now();
  return done.copyWith(
    id: newId(),
    status: TaskStatus.todo,
    dueDate: next,
    reminderAt: reminderAt,
    completedAt: null,
    subtasks: done.subtasks
        .map((s) => Subtask(id: newId(), title: s.title, isDone: false))
        .toList(),
    createdAt: now,
    updatedAt: now,
  );
}

/// Small date helpers kept local to avoid a Flutter dependency.
abstract final class DateUtilsLite {
  static const List<int> _daysPerMonth = [
    31,
    28,
    31,
    30,
    31,
    30,
    31,
    31,
    30,
    31,
    30,
    31,
  ];

  /// Number of days in [month] of [year], accounting for leap years.
  static int daysInMonth(int year, int month) {
    if (month == 2 && _isLeapYear(year)) return 29;
    return _daysPerMonth[month - 1];
  }

  static bool _isLeapYear(int year) =>
      (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
}
