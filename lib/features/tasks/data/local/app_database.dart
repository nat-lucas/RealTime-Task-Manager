import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/sync_config.dart';
import '../models/task.dart';
part 'app_database.g.dart';

@DataClassName('TaskRow')
class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get category => text().withDefault(const Constant('Work'))();
  TextColumn get priority => text().withDefault(const Constant('Medium'))();
  TextColumn get status => text().withDefault(const Constant('Todo'))();
  IntColumn get dueDateMillis => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SyncConfigRow')
class SyncConfigs extends Table {
  TextColumn get id => text()();
  TextColumn get roomCode => text().withDefault(const Constant(''))();
  IntColumn get lastSyncTime => integer().withDefault(const Constant(0))();
  BoolColumn get isSyncEnabled =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
@DriftDatabase(tables: [Tasks, SyncConfigs])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;
  Stream<List<Task>> watchActiveTasks() {
    final query = select(tasks)
      ..where((t) => t.isDeleted.equals(false))
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch().map(
      (rows) => rows.map(_toDomainTask).toList(growable: false),
    );
  }

  /// Returns every task, including soft-deleted ones, for merge operations.
  Future<List<Task>> getAllTasksWithDeleted() async {
    final rows = await select(tasks).get();
    return rows.map(_toDomainTask).toList(growable: false);
  }

  /// Inserts or replaces a single task.
  Future<void> upsertTask(Task task) =>
      into(tasks).insertOnConflictUpdate(_toCompanion(task));

  /// Inserts or replaces a batch of tasks in one transaction.
  Future<void> upsertTasks(List<Task> items) async {
    await batch((b) {
      b.insertAllOnConflictUpdate(
        tasks,
        items.map(_toCompanion).toList(growable: false),
      );
    });
  }

  /// Soft-deletes a task by marking [isDeleted] and bumping [updatedAt].
  Future<void> softDeleteTask(String id, int updatedAt) {
    return (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(isDeleted: const Value(true), updatedAt: Value(updatedAt)),
    );
  }

  /// Removes every task row (used when joining a cloud room).
  Future<void> clearAllTasks() => delete(tasks).go();

  /// Streams the sync config, emitting a default when no row exists yet.
  Stream<SyncConfig> watchSyncConfig() {
    final query = select(syncConfigs)
      ..where((c) => c.id.equals('single_config'));
    return query.watchSingleOrNull().map(
      (row) => row == null ? const SyncConfig() : _toDomainConfig(row),
    );
  }

  /// Reads the current sync config, or a default if none is stored.
  Future<SyncConfig> getSyncConfig() async {
    final row = await (select(
      syncConfigs,
    )..where((c) => c.id.equals('single_config'))).getSingleOrNull();
    return row == null ? const SyncConfig() : _toDomainConfig(row);
  }

  /// Inserts or replaces the single sync-config row.
  Future<void> saveSyncConfig(SyncConfig config) {
    return into(syncConfigs).insertOnConflictUpdate(
      SyncConfigsCompanion(
        id: Value(config.id),
        roomCode: Value(config.roomCode),
        lastSyncTime: Value(config.lastSyncTime),
        isSyncEnabled: Value(config.isSyncEnabled),
      ),
    );
  }

  static Task _toDomainTask(TaskRow row) => Task(
    id: row.id,
    title: row.title,
    description: row.description,
    category: row.category,
    priority: row.priority,
    status: row.status,
    dueDateMillis: row.dueDateMillis,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    isDeleted: row.isDeleted,
  );

  static SyncConfig _toDomainConfig(SyncConfigRow row) => SyncConfig(
    id: row.id,
    roomCode: row.roomCode,
    lastSyncTime: row.lastSyncTime,
    isSyncEnabled: row.isSyncEnabled,
  );

  static TasksCompanion _toCompanion(Task task) => TasksCompanion(
    id: Value(task.id),
    title: Value(task.title),
    description: Value(task.description),
    category: Value(task.category),
    priority: Value(task.priority),
    status: Value(task.status),
    dueDateMillis: Value(task.dueDateMillis),
    createdAt: Value(task.createdAt),
    updatedAt: Value(task.updatedAt),
    isDeleted: Value(task.isDeleted),
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'orbit_plan.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
