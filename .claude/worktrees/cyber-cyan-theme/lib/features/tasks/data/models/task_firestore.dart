import 'package:cloud_firestore/cloud_firestore.dart';

import 'enums.dart';
import 'recurrence.dart';
import 'subtask.dart';
import 'task.dart';

/// Firestore (de)serialization for [Task].
///
/// Kept separate from the model so [Task] stays free of Firestore types.
extension TaskFirestore on Task {
  /// Serializes this task into a Firestore document map.
  ///
  /// `updatedAt` is written as a server timestamp so the cloud is the
  /// authority on edit ordering; date fields become [Timestamp]s and enums
  /// become their stable wire strings.
  Map<String, dynamic> toFirestore() => <String, dynamic>{
    'title': title,
    'description': description,
    'category': category,
    'tags': tags,
    'priority': priority.wire,
    'status': status.wire,
    'dueDate': _toTimestamp(dueDate),
    'reminderAt': _toTimestamp(reminderAt),
    'recurrence': <String, dynamic>{
      'type': recurrence.type.wire,
      'interval': recurrence.interval,
      'until': _toTimestamp(recurrence.until),
    },
    'subtasks': subtasks
        .map(
          (s) => <String, dynamic>{
            'id': s.id,
            'title': s.title,
            'isDone': s.isDone,
          },
        )
        .toList(),
    'assignedTo': assignedTo,
    'createdBy': createdBy,
    'lastEditedBy': lastEditedBy,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': FieldValue.serverTimestamp(),
    'completedAt': _toTimestamp(completedAt),
    'isArchived': isArchived,
    'isDeleted': isDeleted,
    'sortIndex': sortIndex,
  };
}

/// Reconstructs a [Task] from a Firestore document.
///
/// The document id becomes the task id. Pending server timestamps (null while
/// a write is in flight) fall back to [DateTime.now] so the UI can render
/// immediately without nulls.
Task taskFromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
  final data = doc.data() ?? const <String, dynamic>{};
  final now = DateTime.now();
  final recurrenceMap = _asMap(data['recurrence']);

  return Task(
    id: doc.id,
    title: (data['title'] as String?) ?? '',
    description: (data['description'] as String?) ?? '',
    category: (data['category'] as String?) ?? 'Work',
    tags: _asStringList(data['tags']),
    priority: PriorityWire.fromWire(data['priority'] as String?),
    status: TaskStatusWire.fromWire(data['status'] as String?),
    dueDate: _toDate(data['dueDate']),
    reminderAt: _toDate(data['reminderAt']),
    recurrence: Recurrence(
      type: RecurrenceTypeWire.fromWire(recurrenceMap['type'] as String?),
      interval: (recurrenceMap['interval'] as num?)?.toInt() ?? 1,
      until: _toDate(recurrenceMap['until']),
    ),
    subtasks: _asMapList(data['subtasks'])
        .map(
          (m) => Subtask(
            id: (m['id'] as String?) ?? '',
            title: (m['title'] as String?) ?? '',
            isDone: (m['isDone'] as bool?) ?? false,
          ),
        )
        .toList(),
    assignedTo: data['assignedTo'] as String?,
    createdBy: (data['createdBy'] as String?) ?? '',
    lastEditedBy: data['lastEditedBy'] as String?,
    createdAt: _toDate(data['createdAt']) ?? now,
    updatedAt: _toDate(data['updatedAt']) ?? now,
    completedAt: _toDate(data['completedAt']),
    isArchived: (data['isArchived'] as bool?) ?? false,
    isDeleted: (data['isDeleted'] as bool?) ?? false,
    sortIndex: (data['sortIndex'] as num?)?.toInt() ?? 0,
  );
}

Timestamp? _toTimestamp(DateTime? value) =>
    value == null ? null : Timestamp.fromDate(value);

DateTime? _toDate(Object? value) => switch (value) {
  Timestamp t => t.toDate(),
  DateTime d => d,
  int millis => DateTime.fromMillisecondsSinceEpoch(millis),
  _ => null,
};

Map<String, dynamic> _asMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const <String, dynamic>{};

List<String> _asStringList(Object? value) =>
    value is List ? value.map((e) => e.toString()).toList() : const <String>[];

List<Map<String, dynamic>> _asMapList(Object? value) => value is List
    ? value.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList()
    : const <Map<String, dynamic>>[];
