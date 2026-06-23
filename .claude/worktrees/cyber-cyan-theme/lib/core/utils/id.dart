import 'package:uuid/uuid.dart';

const Uuid _uuid = Uuid();

/// Returns a freshly generated v4 identifier for entities such as tasks,
/// subtasks, rooms, and activity events.
String newId() => _uuid.v4();
