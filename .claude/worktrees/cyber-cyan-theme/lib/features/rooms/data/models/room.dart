import 'package:freezed_annotation/freezed_annotation.dart';

part 'room.freezed.dart';
part 'room.g.dart';

/// A shared sync room that scopes a collaborative set of tasks.
@freezed
abstract class Room with _$Room {
  const factory Room({
    required String id,
    required String name,
    required String createdBy,
    required DateTime createdAt,
    @Default(1) int memberCount,
  }) = _Room;

  factory Room.fromJson(Map<String, dynamic> json) => _$RoomFromJson(json);
}
