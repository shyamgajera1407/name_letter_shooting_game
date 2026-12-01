import 'package:flutter_test/flutter_test.dart';
import 'package:shooting_games/domain/game_rules.dart';

void main() {
  group('GameRules', () {
    test('Name Order accepts only the next required letter', () {
      expect(
        GameRules.isCorrectTarget(
          isRequired: true,
          character: 'K',
          mode: GameMode.nameOrder,
          nextLetter: 'K',
          remainingLetters: const ['K', 'S'],
        ),
        isTrue,
      );
      expect(
        GameRules.isCorrectTarget(
          isRequired: true,
          character: 'S',
          mode: GameMode.nameOrder,
          nextLetter: 'K',
          remainingLetters: const ['K', 'S'],
        ),
        isFalse,
      );
    });

    test('Challenge accepts remaining name letters and rejects decoys', () {
      expect(
        GameRules.isCorrectTarget(
          isRequired: true,
          character: 'S',
          mode: GameMode.challenge,
          nextLetter: 'A',
          remainingLetters: const ['A', 'K', 'S'],
        ),
        isTrue,
      );
      expect(
        GameRules.isCorrectTarget(
          isRequired: false,
          character: 'B',
          mode: GameMode.challenge,
          nextLetter: 'A',
          remainingLetters: const ['A', 'K', 'S'],
        ),
        isFalse,
      );
    });

    test(
      'Bomb Survival handles required letters, gold bonuses, and red bombs',
      () {
        expect(
          GameRules.isCorrectTarget(
            isRequired: true,
            character: 'A',
            mode: GameMode.bombSurvival,
            nextLetter: 'A',
            remainingLetters: const ['A', 'B'],
          ),
          isTrue,
        );
        expect(
          GameRules.isCorrectTarget(
            isRequired: true,
            character: '★',
            mode: GameMode.bombSurvival,
            nextLetter: 'A',
            remainingLetters: const ['A', 'B'],
            kind: TargetKind.goldStar,
          ),
          isTrue,
        );
        expect(
          GameRules.isCorrectTarget(
            isRequired: true,
            character: '+',
            mode: GameMode.bombSurvival,
            nextLetter: 'A',
            remainingLetters: const ['A', 'B'],
            kind: TargetKind.goldShield,
          ),
          isTrue,
        );
        expect(
          GameRules.isCorrectTarget(
            isRequired: false,
            character: '!',
            mode: GameMode.bombSurvival,
            nextLetter: 'A',
            remainingLetters: const ['A', 'B'],
            kind: TargetKind.redBomb,
          ),
          isFalse,
        );
      },
    );
  });
}
