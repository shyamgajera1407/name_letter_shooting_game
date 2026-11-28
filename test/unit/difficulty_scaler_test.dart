import 'package:flutter_test/flutter_test.dart';
import 'package:shooting_games/game/systems/difficulty_scaler.dart';

void main() {
  group('DifficultyScaler', () {
    test('sets starting lives per difficulty', () {
      expect(DifficultyScaler.startingLives('easy'), 5);
      expect(DifficultyScaler.startingLives('normal'), 3);
      expect(DifficultyScaler.startingLives('hard'), 2);
    });

    test('raises target speed by round and clamps at each difficulty cap', () {
      expect(DifficultyScaler.targetSpeed(difficulty: 'easy', round: 1), 70);
      expect(DifficultyScaler.targetSpeed(difficulty: 'normal', round: 2), 110);
      expect(DifficultyScaler.targetSpeed(difficulty: 'hard', round: 100), 250);
    });
  });
}
