import 'dart:math';

const String _roomCodeAlphabet = 'ABCDEFGHJKLMNOPQRSTUVWXYZ23456789';


String generateRoomCode([Random? random]) {
  final rng = random ?? Random();
  final suffix = List.generate(
    6,
    (_) => _roomCodeAlphabet[rng.nextInt(_roomCodeAlphabet.length)],
  ).join();
  return 'ORBIT-$suffix';
}
