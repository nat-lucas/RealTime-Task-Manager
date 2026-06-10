// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Task _$TaskFromJson(Map<String, dynamic> json) => _Task(
  id: json['id'] as String,
  title: json['title'] as String,
  description: json['description'] as String? ?? '',
  category: json['category'] as String? ?? 'Work',
  priority: json['priority'] as String? ?? 'Medium',
  status: json['status'] as String? ?? 'Todo',
  dueDateMillis: (json['dueDateMillis'] as num?)?.toInt(),
  createdAt: (json['createdAt'] as num).toInt(),
  updatedAt: (json['updatedAt'] as num).toInt(),
  isDeleted: json['isDeleted'] as bool? ?? false,
);

Map<String, dynamic> _$TaskToJson(_Task instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'category': instance.category,
  'priority': instance.priority,
  'status': instance.status,
  'dueDateMillis': instance.dueDateMillis,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
  'isDeleted': instance.isDeleted,
};
