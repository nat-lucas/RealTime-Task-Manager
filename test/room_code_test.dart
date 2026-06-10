import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:realtime_task_manager/core/utils/room_code_generator.dart';

void main() {
  group('generateRoomCode', () {
    test('uses the ORBIT- prefix and a six-character suffix', () {
      final code = generateRoomCode(Random(42));

      expect(code, startsWith('ORBIT-'));
      expect(code.length, 'ORBIT-'.length + 6);
    });

    test('only draws from the unambiguous alphabet', () {
      const allowed = 'ABCDEFGHJKLMNOPQRSTUVWXYZ23456789';
      final suffix = generateRoomCode(Random(7)).substring('ORBIT-'.length);

      for (final char in suffix.split('')) {
        expect(allowed.contains(char), isTrue, reason: 'unexpected: $char');
      }
    });
  });
}
