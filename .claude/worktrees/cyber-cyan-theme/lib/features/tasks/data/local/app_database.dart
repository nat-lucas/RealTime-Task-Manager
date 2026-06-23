import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../models/enums.dart';
import '../models/recurrence.dart';
import '../models/subtask.dart';
import '../models/task.dart';

part 'app_database.g.dart';

/// Mirror of [Task] for instant cold-start, offline render, and local search.
///
/// `scopeKey` identifies the owning collection (`personal` or `room:<id>`) so a
/// single table can cache multiple scopes. Complex fields are stored as JSON
/// text to keep the schema flat and portable.
@DataClassName('TaskRow')
class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get scopeKey => text()();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get category => text().withDefault(const Constant('Work'))();
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  TextColumn get priority => text().withDefault(const Constant('medium'))();
  TextColumn get status => text().withDefault(const Constant('todo'))();
  IntColumn get dueDateMillis => integer().nullable()();
  IntColumn get reminderAtMillis => integer().nullable()();
  TextColumn get recurrenceJson => text().withDefault(const Constant('{}'))();
  TextColumn get subtasksJson => text().withDefault(const Constant('[]'))();
  TextColumn get assignedTo => text().nullable()();
  TextColumn get createdBy => text().withDefault(const Constant(''))();
  TextColumn get lastEditedBy => text().nullable()();
  IntColumn get createdAtMillis => integer()();
  IntColumn get updatedAtMillis => integer()();
  IntColumn get completedAtMillis => integer().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  IntColumn get sortIndex => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Key/value store for small app flags (theme, analytics opt-out, onboarding).
@DataClassName('AppSettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Drift database backing the local cache and settings store.
@DriftDatabase(tables: [Tasks, AppSettings], daos: [TaskDao, SettingsDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Test/seam constructor accepting an explicit [executor].
  AppDatabase.forExecutor(super.executor);

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'orbit_plan.sqlite'));
    if (!Platform.isAndroid && !Platform.isIOS) {
      // Keep sqlite3 temp files inside the app's sandbox on desktop.
      sqlite3.tempDirectory = (await getTemporaryDirectory()).path;
    }
    return NativeDatabase.createInBackground(file);
  });
}

/// Maps a [Task] to a drift companion for the given [scopeKey].
TasksCompanion taskToCompanion(Task task, String scopeKey) => TasksCompanion(
  id: Value(task.id),
  scopeKey: Value(scopeKey),
  title: Value(task.title),
  description: Value(task.description),
  category: Value(task.category),
  tagsJson: Value(jsonEncode(task.tags)),
  priority: Value(task.priority.wire),
  status: Value(task.status.wire),
  dueDateMillis: Value(task.dueDate?.millisecondsSinceEpoch),
  reminderAtMillis: Value(task.reminderAt?.millisecondsSinceEpoch),
  recurrenceJson: Value(
    jsonEncode({
      'type': task.recurrence.type.wire,
      'interval': task.recurrence.interval,
      'until': task.recurrence.until?.millisecondsSinceEpoch,
    }),
  ),
  subtasksJson: Value(
    jsonEncode(
      task.subtasks
          .map((s) => {'id': s.id, 'title': s.title, 'isDone': s.isDone})
          .toList(),
    ),
  ),
  assignedTo: Value(task.assignedTo),
  createdBy: Value(task.createdBy),
  lastEditedBy: Value(task.lastEditedBy),
  createdAtMillis: Value(task.createdAt.millisecondsSinceEpoch),
  updatedAtMillis: Value(task.updatedAt.millisecondsSinceEpoch),
  completedAtMillis: Value(task.completedAt?.millisecondsSinceEpoch),
  isArchived: Value(task.isArchived),
  isDeleted: Value(task.isDeleted),
  sortIndex: Value(task.sortIndex),
);

/// Maps a drift [TaskRow] back to a [Task].
Task taskFromRow(TaskRow row) {
  final recurrenceMap =
      jsonDecode(row.recurrenceJson) as Map<String, dynamic>? ?? const {};
  final subtaskList = (jsonDecode(row.subtasksJson) as List?) ?? const [];
  final tagList = (jsonDecode(row.tagsJson) as List?) ?? const [];

  return Task(
    id: row.id,
    title: row.title,
    description: row.description,
    category: row.category,
    tags: tagList.map((e) => e.toString()).toList(),
    priority: PriorityWire.fromWire(row.priority),
    status: TaskStatusWire.fromWire(row.status),
    dueDate: _fromMillis(row.dueDateMillis),
    reminderAt: _fromMillis(row.reminderAtMillis),
    recurrence: Recurrence(
      type: RecurrenceTypeWire.fromWire(recurrenceMap['type'] as String?),
      interval: (recurrenceMap['interval'] as num?)?.toInt() ?? 1,
      until: _fromMillis((recurrenceMap['until'] as num?)?.toInt()),
    ),
    subtasks: subtaskList
        .whereType<Map>()
        .map(
          (m) => Subtask(
            id: (m['id'] as String?) ?? '',
            title: (m['title'] as String?) ?? '',
            isDone: (m['isDone'] as bool?) ?? false,
          ),
        )
        .toList(),
    assignedTo: row.assignedTo,
    createdBy: row.createdBy,
    lastEditedBy: row.lastEditedBy,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAtMillis),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAtMillis),
    completedAt: _fromMillis(row.completedAtMillis),
    isArchived: row.isArchived,
    isDeleted: row.isDeleted,
    sortIndex: row.sortIndex,
  );
}

DateTime? _fromMillis(int? millis) =>
    millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);

/// Data-access object for cached tasks.
@DriftAccessor(tables: [Tasks])
class TaskDao extends DatabaseAccessor<AppDatabase> with _$TaskDaoMixin {
  TaskDao(super.db);

  /// Watches all tasks for [scopeKey], ordered by sort index then update time.
  Stream<List<Task>> watchTasks(String scopeKey) {
    final query = select(tasks)
      ..where((t) => t.scopeKey.equals(scopeKey))
      ..orderBy([
        (t) => OrderingTerm(expression: t.sortIndex),
        (t) => OrderingTerm(
          expression: t.updatedAtMillis,
          mode: OrderingMode.desc,
        ),
      ]);
    return query.watch().map((rows) => rows.map(taskFromRow).toList());
  }

  /// Inserts or replaces a single [task] under [scopeKey].
  Future<void> upsertTask(Task task, String scopeKey) =>
      into(tasks).insertOnConflictUpdate(taskToCompanion(task, scopeKey));

  /// Inserts or replaces all [items] under [scopeKey] in one batch.
  Future<void> upsertAll(List<Task> items, String scopeKey) => batch((b) {
    for (final task in items) {
      b.insert(
        tasks,
        taskToCompanion(task, scopeKey),
        onConflict: DoUpdate((_) => taskToCompanion(task, scopeKey)),
      );
    }
  });

  /// Removes a single task by [id].
  Future<void> deleteById(String id) =>
      (delete(tasks)..where((t) => t.id.equals(id))).go();

  /// Removes every cached task for [scopeKey].
  Future<void> deleteByScope(String scopeKey) =>
      (delete(tasks)..where((t) => t.scopeKey.equals(scopeKey))).go();

  /// Returns all cached tasks for [scopeKey], ignoring filters.
  Future<List<Task>> getByScope(String scopeKey) async {
    final rows = await (select(
      tasks,
    )..where((t) => t.scopeKey.equals(scopeKey))).get();
    return rows.map(taskFromRow).toList();
  }

  /// Searches [scopeKey] tasks by a case-insensitive substring over title,
  /// description, and tags.
  Future<List<Task>> searchTasks(String scopeKey, String query) async {
    final like = '%${query.toLowerCase()}%';
    final result =
        await (select(tasks)..where(
              (t) =>
                  t.scopeKey.equals(scopeKey) &
                  (t.title.lower().like(like) |
                      t.description.lower().like(like) |
                      t.tagsJson.lower().like(like)),
            ))
            .get();
    return result.map(taskFromRow).toList();
  }
}

/// Data-access object for the key/value settings store.
@DriftAccessor(tables: [AppSettings])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  /// Reads the value for [key], or `null` when absent.
  Future<String?> getValue(String key) async {
    final row = await (select(
      appSettings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  /// Writes [value] under [key], replacing any existing entry.
  Future<void> setValue(String key, String value) => into(
    appSettings,
  ).insertOnConflictUpdate(AppSettingRow(key: key, value: value));
}
