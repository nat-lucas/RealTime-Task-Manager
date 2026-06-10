import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realtime_task_manager/features/tasks/data/local/app_database.dart';
import 'package:realtime_task_manager/features/tasks/data/models/sync_config.dart';
import 'package:realtime_task_manager/features/tasks/data/models/task.dart';

Task _task(String id, {bool isDeleted = false}) => Task(
  id: id,
  title: 'task-$id',
  createdAt: int.parse(id),
  updatedAt: int.parse(id),
  isDeleted: isDeleted,
);

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('watchActiveTasks excludes soft-deleted rows, newest first', () async {
    await db.upsertTasks([_task('1'), _task('2'), _task('3', isDeleted: true)]);

    final active = await db.watchActiveTasks().first;

    expect(active.map((t) => t.id), ['2', '1']);
  });

  test('getAllTasksWithDeleted includes soft-deleted rows', () async {
    await db.upsertTasks([_task('1'), _task('2', isDeleted: true)]);

    final all = await db.getAllTasksWithDeleted();

    expect(all.map((t) => t.id).toSet(), {'1', '2'});
  });

  test('softDeleteTask marks the row deleted and bumps updatedAt', () async {
    await db.upsertTask(_task('1'));

    await db.softDeleteTask('1', 999);

    final all = await db.getAllTasksWithDeleted();
    expect(all.single.isDeleted, isTrue);
    expect(all.single.updatedAt, 999);
    expect(await db.watchActiveTasks().first, isEmpty);
  });

  test('sync config defaults to local-only and persists updates', () async {
    expect(await db.getSyncConfig(), const SyncConfig());

    await db.saveSyncConfig(
      const SyncConfig(roomCode: 'ORBIT-TEST', isSyncEnabled: true),
    );

    final stored = await db.getSyncConfig();
    expect(stored.roomCode, 'ORBIT-TEST');
    expect(stored.isSyncEnabled, isTrue);
  });

  test('clearAllTasks removes every row', () async {
    await db.upsertTasks([_task('1'), _task('2', isDeleted: true)]);

    await db.clearAllTasks();

    expect(await db.getAllTasksWithDeleted(), isEmpty);
  });
}
