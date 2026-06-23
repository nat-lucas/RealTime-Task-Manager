import 'dart:math';

/// Alphabet used for room codes. Ambiguous characters (I, O, 0, 1) are
/// excluded so codes are easy to read aloud and type.
const String _roomAlphabet = 'ABCDEFGHJKLMNOPQRSTUVWXYZ23456789';

const String _roomPrefix = 'ORBIT-';

final RegExp _roomCodePattern = RegExp(r'^ORBIT-[A-HJ-NP-Z2-9]{6}$');

final Random _random = Random.secure();

/// Generates a new shareable room code such as `ORBIT-7QK2MF`.
String generateRoomCode() {
  final buffer = StringBuffer(_roomPrefix);
  for (var i = 0; i < 6; i++) {
    buffer.write(_roomAlphabet[_random.nextInt(_roomAlphabet.length)]);
  }
  return buffer.toString();
}

/// Normalizes user input into the canonical room-code casing and spacing.
String normalizeRoomCode(String input) => input.trim().toUpperCase();

/// Returns whether [code] matches the strict room-code format.
///
/// Validity is advisory: join attempts may still proceed with any non-empty
/// normalized string, but UI can use this to surface gentle guidance.
bool isValidRoomCode(String code) =>
    _roomCodePattern.hasMatch(normalizeRoomCode(code));
