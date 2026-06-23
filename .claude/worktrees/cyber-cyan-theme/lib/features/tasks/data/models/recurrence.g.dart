// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurrence.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Recurrence _$RecurrenceFromJson(Map<String, dynamic> json) => _Recurrence(
  type:
      $enumDecodeNullable(_$RecurrenceTypeEnumMap, json['type']) ??
      RecurrenceType.none,
  interval: (json['interval'] as num?)?.toInt() ?? 1,
  until: json['until'] == null ? null : DateTime.parse(json['until'] as String),
);

Map<String, dynamic> _$RecurrenceToJson(_Recurrence instance) =>
    <String, dynamic>{
      'type': _$RecurrenceTypeEnumMap[instance.type]!,
      'interval': instance.interval,
      'until': instance.until?.toIso8601String(),
    };

const _$RecurrenceTypeEnumMap = {
  RecurrenceType.none: 'none',
  RecurrenceType.daily: 'daily',
  RecurrenceType.weekly: 'weekly',
  RecurrenceType.monthly: 'monthly',
  RecurrenceType.custom: 'custom',
};
