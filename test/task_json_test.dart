import 'package:flutter_test/flutter_test.dart';
import 'package:realtime_task_manager/features/tasks/data/models/task.dart';

void main() {
  group('Task JSON interop', () {
    test('uses camelCase keys matching the Android payload', () {
      const task = Task(
        id: 'id-1',
        title: 'Launch',
        description: 'desc',
        category: 'Work',
        priority: 'High',
        status: 'InProgress',
        dueDateMillis: 123,
        createdAt: 10,
        updatedAt: 20,
        isDeleted: true,
      );

      final json = task.toJson();

      expect(
        json.keys,
        containsAll(['dueDateMillis', 'createdAt', 'isDeleted']),
      );
      expect(json.keys, isNot(contains('due_date_millis')));
      expect(json['dueDateMillis'], 123);
      expect(json['isDeleted'], true);
    });

    test('round-trips through fromJson/toJson', () {
      final json = <String, dynamic>{
        'id': 'abc',
        'title': 'Sync test',
        'description': '',
        'category': 'Ideas',
        'priority': 'Low',
        'status': 'Done',
        'dueDateMillis': null,
        'createdAt': 1,
        'updatedAt': 2,
        'isDeleted': false,
      };

      final task = Task.fromJson(json);

      expect(task.title, 'Sync test');
      expect(task.dueDateMillis, isNull);
      expect(task.toJson(), json);
    });

    test('applies defaults for omitted optional fields', () {
      final task = Task.fromJson(<String, dynamic>{
        'id': 'x',
        'title': 'minimal',
        'createdAt': 0,
        'updatedAt': 0,
      });

      expect(task.description, '');
      expect(task.category, 'Work');
      expect(task.priority, 'Medium');
      expect(task.status, 'Todo');
      expect(task.isDeleted, isFalse);
    });
  });
}
