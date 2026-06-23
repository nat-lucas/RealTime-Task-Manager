import 'package:freezed_annotation/freezed_annotation.dart';

part 'room_member.freezed.dart';
part 'room_member.g.dart';

/// Role of a member within a room.
enum MemberRole {
  @JsonValue('owner')
  owner,
  @JsonValue('member')
  member,
}

/// A participant in a shared room.
@freezed
abstract class RoomMember with _$RoomMember {
  const factory RoomMember({
    required String uid,
    required DateTime joinedAt,
    @Default(MemberRole.member) MemberRole role,
    @Default('') String displayName,
  }) = _RoomMember;

  factory RoomMember.fromJson(Map<String, dynamic> json) =>
      _$RoomMemberFromJson(json);
}
