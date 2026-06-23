import '../data/models/subtask.dart';

/// Number of completed subtasks in [subtasks].
int doneCount(List<Subtask> subtasks) => subtasks.where((s) => s.isDone).length;

/// Total number of subtasks in [subtasks].
int totalCount(List<Subtask> subtasks) => subtasks.length;

/// Completion ratio of [subtasks] in the range 0.0–1.0.
///
/// Returns 0 when there are no subtasks.
double subtaskProgress(List<Subtask> subtasks) {
  final total = subtasks.length;
  if (total == 0) return 0;
  return doneCount(subtasks) / total;
}
