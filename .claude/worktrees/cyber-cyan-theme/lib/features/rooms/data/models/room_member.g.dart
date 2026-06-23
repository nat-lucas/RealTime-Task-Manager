// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_member.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RoomMember _$RoomMemberFromJson(Map<String, dynamic> json) => _RoomMember(
  uid: json['uid'] as String,
  joinedAt: DateTime.parse(json['joinedAt'] as String),
  role:
      $enumDecodeNullable(_$MemberRoleEnumMap, json['role']) ??
      MemberRole.member,
  displayName: json['displayName'] as String? ?? '',
);

Map<String, dynamic> _$RoomMemberToJson(_RoomMember instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'joinedAt': instance.joinedAt.toIso8601String(),
      'role': _$MemberRoleEnumMap[instance.role]!,
      'displayName': instance.displayName,
    };

const _$MemberRoleEnumMap = {
  MemberRole.owner: 'owner',
  MemberRole.member: 'member',
};
