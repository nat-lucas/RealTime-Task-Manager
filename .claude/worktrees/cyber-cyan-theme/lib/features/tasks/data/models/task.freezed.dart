// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Task {

 String get id; String get title; String get description; String get category; List<String> get tags; Priority get priority; TaskStatus get status; DateTime? get dueDate; DateTime? get reminderAt; Recurrence get recurrence; List<Subtask> get subtasks; String? get assignedTo; String get createdBy; String? get lastEditedBy; DateTime get createdAt; DateTime get updatedAt; DateTime? get completedAt; bool get isArchived; bool get isDeleted; int get sortIndex;
/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskCopyWith<Task> get copyWith => _$TaskCopyWithImpl<Task>(this as Task, _$identity);

  /// Serializes this Task to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Task&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other.tags, tags)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.status, status) || other.status == status)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.reminderAt, reminderAt) || other.reminderAt == reminderAt)&&(identical(other.recurrence, recurrence) || other.recurrence == recurrence)&&const DeepCollectionEquality().equals(other.subtasks, subtasks)&&(identical(other.assignedTo, assignedTo) || other.assignedTo == assignedTo)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.lastEditedBy, lastEditedBy) || other.lastEditedBy == lastEditedBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.sortIndex, sortIndex) || other.sortIndex == sortIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,title,description,category,const DeepCollectionEquality().hash(tags),priority,status,dueDate,reminderAt,recurrence,const DeepCollectionEquality().hash(subtasks),assignedTo,createdBy,lastEditedBy,createdAt,updatedAt,completedAt,isArchived,isDeleted,sortIndex]);

@override
String toString() {
  return 'Task(id: $id, title: $title, description: $description, category: $category, tags: $tags, priority: $priority, status: $status, dueDate: $dueDate, reminderAt: $reminderAt, recurrence: $recurrence, subtasks: $subtasks, assignedTo: $assignedTo, createdBy: $createdBy, lastEditedBy: $lastEditedBy, createdAt: $createdAt, updatedAt: $updatedAt, completedAt: $completedAt, isArchived: $isArchived, isDeleted: $isDeleted, sortIndex: $sortIndex)';
}


}

/// @nodoc
abstract mixin class $TaskCopyWith<$Res>  {
  factory $TaskCopyWith(Task value, $Res Function(Task) _then) = _$TaskCopyWithImpl;
@useResult
$Res call({
 String id, String title, String description, String category, List<String> tags, Priority priority, TaskStatus status, DateTime? dueDate, DateTime? reminderAt, Recurrence recurrence, List<Subtask> subtasks, String? assignedTo, String createdBy, String? lastEditedBy, DateTime createdAt, DateTime updatedAt, DateTime? completedAt, bool isArchived, bool isDeleted, int sortIndex
});


$RecurrenceCopyWith<$Res> get recurrence;

}
/// @nodoc
class _$TaskCopyWithImpl<$Res>
    implements $TaskCopyWith<$Res> {
  _$TaskCopyWithImpl(this._self, this._then);

  final Task _self;
  final $Res Function(Task) _then;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = null,Object? category = null,Object? tags = null,Object? priority = null,Object? status = null,Object? dueDate = freezed,Object? reminderAt = freezed,Object? recurrence = null,Object? subtasks = null,Object? assignedTo = freezed,Object? createdBy = null,Object? lastEditedBy = freezed,Object? createdAt = null,Object? updatedAt = null,Object? completedAt = freezed,Object? isArchived = null,Object? isDeleted = null,Object? sortIndex = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as Priority,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskStatus,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,recurrence: null == recurrence ? _self.recurrence : recurrence // ignore: cast_nullable_to_non_nullable
as Recurrence,subtasks: null == subtasks ? _self.subtasks : subtasks // ignore: cast_nullable_to_non_nullable
as List<Subtask>,assignedTo: freezed == assignedTo ? _self.assignedTo : assignedTo // ignore: cast_nullable_to_non_nullable
as String?,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,lastEditedBy: freezed == lastEditedBy ? _self.lastEditedBy : lastEditedBy // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,sortIndex: null == sortIndex ? _self.sortIndex : sortIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecurrenceCopyWith<$Res> get recurrence {
  
  return $RecurrenceCopyWith<$Res>(_self.recurrence, (value) {
    return _then(_self.copyWith(recurrence: value));
  });
}
}


/// Adds pattern-matching-related methods to [Task].
extension TaskPatterns on Task {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Task value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Task value)  $default,){
final _that = this;
switch (_that) {
case _Task():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Task value)?  $default,){
final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String description,  String category,  List<String> tags,  Priority priority,  TaskStatus status,  DateTime? dueDate,  DateTime? reminderAt,  Recurrence recurrence,  List<Subtask> subtasks,  String? assignedTo,  String createdBy,  String? lastEditedBy,  DateTime createdAt,  DateTime updatedAt,  DateTime? completedAt,  bool isArchived,  bool isDeleted,  int sortIndex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.category,_that.tags,_that.priority,_that.status,_that.dueDate,_that.reminderAt,_that.recurrence,_that.subtasks,_that.assignedTo,_that.createdBy,_that.lastEditedBy,_that.createdAt,_that.updatedAt,_that.completedAt,_that.isArchived,_that.isDeleted,_that.sortIndex);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String description,  String category,  List<String> tags,  Priority priority,  TaskStatus status,  DateTime? dueDate,  DateTime? reminderAt,  Recurrence recurrence,  List<Subtask> subtasks,  String? assignedTo,  String createdBy,  String? lastEditedBy,  DateTime createdAt,  DateTime updatedAt,  DateTime? completedAt,  bool isArchived,  bool isDeleted,  int sortIndex)  $default,) {final _that = this;
switch (_that) {
case _Task():
return $default(_that.id,_that.title,_that.description,_that.category,_that.tags,_that.priority,_that.status,_that.dueDate,_that.reminderAt,_that.recurrence,_that.subtasks,_that.assignedTo,_that.createdBy,_that.lastEditedBy,_that.createdAt,_that.updatedAt,_that.completedAt,_that.isArchived,_that.isDeleted,_that.sortIndex);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String description,  String category,  List<String> tags,  Priority priority,  TaskStatus status,  DateTime? dueDate,  DateTime? reminderAt,  Recurrence recurrence,  List<Subtask> subtasks,  String? assignedTo,  String createdBy,  String? lastEditedBy,  DateTime createdAt,  DateTime updatedAt,  DateTime? completedAt,  bool isArchived,  bool isDeleted,  int sortIndex)?  $default,) {final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.category,_that.tags,_that.priority,_that.status,_that.dueDate,_that.reminderAt,_that.recurrence,_that.subtasks,_that.assignedTo,_that.createdBy,_that.lastEditedBy,_that.createdAt,_that.updatedAt,_that.completedAt,_that.isArchived,_that.isDeleted,_that.sortIndex);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Task implements Task {
  const _Task({required this.id, required this.title, this.description = '', this.category = 'Work', final  List<String> tags = const <String>[], this.priority = Priority.medium, this.status = TaskStatus.todo, this.dueDate, this.reminderAt, this.recurrence = const Recurrence(), final  List<Subtask> subtasks = const <Subtask>[], this.assignedTo, required this.createdBy, this.lastEditedBy, required this.createdAt, required this.updatedAt, this.completedAt, this.isArchived = false, this.isDeleted = false, this.sortIndex = 0}): _tags = tags,_subtasks = subtasks;
  factory _Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);

@override final  String id;
@override final  String title;
@override@JsonKey() final  String description;
@override@JsonKey() final  String category;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey() final  Priority priority;
@override@JsonKey() final  TaskStatus status;
@override final  DateTime? dueDate;
@override final  DateTime? reminderAt;
@override@JsonKey() final  Recurrence recurrence;
 final  List<Subtask> _subtasks;
@override@JsonKey() List<Subtask> get subtasks {
  if (_subtasks is EqualUnmodifiableListView) return _subtasks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_subtasks);
}

@override final  String? assignedTo;
@override final  String createdBy;
@override final  String? lastEditedBy;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  DateTime? completedAt;
@override@JsonKey() final  bool isArchived;
@override@JsonKey() final  bool isDeleted;
@override@JsonKey() final  int sortIndex;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskCopyWith<_Task> get copyWith => __$TaskCopyWithImpl<_Task>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Task&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other._tags, _tags)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.status, status) || other.status == status)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.reminderAt, reminderAt) || other.reminderAt == reminderAt)&&(identical(other.recurrence, recurrence) || other.recurrence == recurrence)&&const DeepCollectionEquality().equals(other._subtasks, _subtasks)&&(identical(other.assignedTo, assignedTo) || other.assignedTo == assignedTo)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.lastEditedBy, lastEditedBy) || other.lastEditedBy == lastEditedBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.sortIndex, sortIndex) || other.sortIndex == sortIndex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,title,description,category,const DeepCollectionEquality().hash(_tags),priority,status,dueDate,reminderAt,recurrence,const DeepCollectionEquality().hash(_subtasks),assignedTo,createdBy,lastEditedBy,createdAt,updatedAt,completedAt,isArchived,isDeleted,sortIndex]);

@override
String toString() {
  return 'Task(id: $id, title: $title, description: $description, category: $category, tags: $tags, priority: $priority, status: $status, dueDate: $dueDate, reminderAt: $reminderAt, recurrence: $recurrence, subtasks: $subtasks, assignedTo: $assignedTo, createdBy: $createdBy, lastEditedBy: $lastEditedBy, createdAt: $createdAt, updatedAt: $updatedAt, completedAt: $completedAt, isArchived: $isArchived, isDeleted: $isDeleted, sortIndex: $sortIndex)';
}


}

/// @nodoc
abstract mixin class _$TaskCopyWith<$Res> implements $TaskCopyWith<$Res> {
  factory _$TaskCopyWith(_Task value, $Res Function(_Task) _then) = __$TaskCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String description, String category, List<String> tags, Priority priority, TaskStatus status, DateTime? dueDate, DateTime? reminderAt, Recurrence recurrence, List<Subtask> subtasks, String? assignedTo, String createdBy, String? lastEditedBy, DateTime createdAt, DateTime updatedAt, DateTime? completedAt, bool isArchived, bool isDeleted, int sortIndex
});


@override $RecurrenceCopyWith<$Res> get recurrence;

}
/// @nodoc
class __$TaskCopyWithImpl<$Res>
    implements _$TaskCopyWith<$Res> {
  __$TaskCopyWithImpl(this._self, this._then);

  final _Task _self;
  final $Res Function(_Task) _then;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = null,Object? category = null,Object? tags = null,Object? priority = null,Object? status = null,Object? dueDate = freezed,Object? reminderAt = freezed,Object? recurrence = null,Object? subtasks = null,Object? assignedTo = freezed,Object? createdBy = null,Object? lastEditedBy = freezed,Object? createdAt = null,Object? updatedAt = null,Object? completedAt = freezed,Object? isArchived = null,Object? isDeleted = null,Object? sortIndex = null,}) {
  return _then(_Task(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as Priority,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskStatus,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,recurrence: null == recurrence ? _self.recurrence : recurrence // ignore: cast_nullable_to_non_nullable
as Recurrence,subtasks: null == subtasks ? _self._subtasks : subtasks // ignore: cast_nullable_to_non_nullable
as List<Subtask>,assignedTo: freezed == assignedTo ? _self.assignedTo : assignedTo // ignore: cast_nullable_to_non_nullable
as String?,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,lastEditedBy: freezed == lastEditedBy ? _self.lastEditedBy : lastEditedBy // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,sortIndex: null == sortIndex ? _self.sortIndex : sortIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecurrenceCopyWith<$Res> get recurrence {
  
  return $RecurrenceCopyWith<$Res>(_self.recurrence, (value) {
    return _then(_self.copyWith(recurrence: value));
  });
}
}

// dart format on
