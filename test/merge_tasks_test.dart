import 'package:flutter_test/flutter_test.dart';
import 'package:realtime_task_manager/features/tasks/data/models/task.dart';
import 'package:realtime_task_manager/features/tasks/data/repository/task_repository.dart';

Task _task(
  String id, {
  int updatedAt = 0,
  bool isDeleted = false,
  String title = 'T',
}) {
  return Task(
    id: id,
    title: title,
    createdAt: 0,
    updatedAt: updatedAt,
    isDeleted: isDeleted,
  );
}

void main() {
  group('TaskRepository.mergeTasks', () {
    test('keeps cloud-only tasks', () {
      final merged = TaskRepository.mergeTasks([
        _task('a', updatedAt: 5),
      ], const []);

      expect(merged, hasLength(1));
      expect(merged.single.id, 'a');
    });

    test('keeps local-only tasks', () {
      final merged = TaskRepository.mergeTasks(const [], [
        _task('b', updatedAt: 5),
      ]);

      expect(merged, hasLength(1));
      expect(merged.single.id, 'b');
    });

    test('newer local overwrites older cloud on conflict', () {
      final merged = TaskRepository.mergeTasks(
        [_task('a', updatedAt: 5, title: 'cloud')],
        [_task('a', updatedAt: 10, title: 'local')],
      );

      expect(merged, hasLength(1));
      expect(merged.single.title, 'local');
    });

    test('older local does not overwrite newer cloud', () {
      final merged = TaskRepository.mergeTasks(
        [_task('a', updatedAt: 10, title: 'cloud')],
        [_task('a', updatedAt: 5, title: 'local')],
      );

      expect(merged, hasLength(1));
      expect(merged.single.title, 'cloud');
    });

    test('local wins ties (updatedAt equal)', () {
      final merged = TaskRepository.mergeTasks(
        [_task('a', updatedAt: 7, title: 'cloud')],
        [_task('a', updatedAt: 7, title: 'local')],
      );

      expect(merged, hasLength(1));
      expect(merged.single.title, 'local');
    });

    test('deleted local task propagates into the merge', () {
      final merged = TaskRepository.mergeTasks(
        [_task('a', updatedAt: 1, title: 'cloud')],
        [_task('a', updatedAt: 9, isDeleted: true, title: 'local')],
      );

      expect(merged, hasLength(1));
      expect(merged.single.isDeleted, isTrue);
    });

    test('merges disjoint cloud and local sets by id', () {
      final merged = TaskRepository.mergeTasks(
        [_task('a', updatedAt: 1)],
        [_task('b', updatedAt: 1)],
      );

      expect(merged.map((t) => t.id).toSet(), {'a', 'b'});
    });
  });
}
