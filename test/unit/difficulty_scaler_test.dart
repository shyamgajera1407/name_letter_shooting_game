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

    test(
      'randomizedTargetSpeed produces fast arcade speeds and caps safely',
      () {
        final normalMin = DifficultyScaler.randomizedTargetSpeed(
          difficulty: 'normal',
          round: 1,
          randomFactor: 0.0,
        );
        final normalMax = DifficultyScaler.randomizedTargetSpeed(
          difficulty: 'normal',
          round: 1,
          randomFactor: 1.0,
        );
        final normalDecoy = DifficultyScaler.randomizedTargetSpeed(
          difficulty: 'normal',
          round: 1,
          randomFactor: 0.0,
          isDecoy: true,
        );
        final randomModeMin = DifficultyScaler.randomizedTargetSpeed(
          difficulty: 'normal',
          round: 1,
          randomFactor: 0.0,
          isRandomMode: true,
        );
        final hardCap = DifficultyScaler.randomizedTargetSpeed(
          difficulty: 'hard',
          round: 50,
          randomFactor: 1.0,
          isDecoy: true,
          isRandomMode: true,
        );

        expect(normalMin, 185.0);
        expect(normalMax, greaterThan(normalMin));
        expect(normalDecoy, greaterThan(normalMin));
        expect(randomModeMin, greaterThan(normalMin));
        expect(hardCap, 420.0);
      },
    );

    test('caps bonus lives and scales bomb count per round', () {
      expect(DifficultyScaler.maxLivesCap('easy'), 7);
      expect(DifficultyScaler.maxLivesCap('normal'), 5);
      expect(DifficultyScaler.maxLivesCap('hard'), 4);
      expect(DifficultyScaler.maxBombsForRound(1), 1);
      expect(DifficultyScaler.maxBombsForRound(2), 2);
      expect(DifficultyScaler.maxBombsForRound(5), 3);
    });
  });
}
