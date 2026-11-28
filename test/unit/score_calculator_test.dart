import 'package:flutter_test/flutter_test.dart';
import 'package:shooting_games/domain/score_calculator.dart';

void main() {
  group('ScoreCalculator', () {
    test('returns zero accuracy when no shots were fired', () {
      expect(
        ScoreCalculator.calculateAccuracy(correctShots: 0, wrongShots: 0),
        0,
      );
    });

    test('calculates accuracy from correct and wrong shots', () {
      expect(
        ScoreCalculator.calculateAccuracy(correctShots: 8, wrongShots: 2),
        80,
      );
    });
  });
}
