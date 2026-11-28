/// Game mode and shot validation rules.
enum GameMode { nameOrder, challenge, random15 }

class GameRules {
  GameRules._();

  static bool isCorrectTarget({
    required bool isRequired,
    required String character,
    required GameMode mode,
    required String? nextLetter,
    required List<String> remainingLetters,
  }) {
    if (!isRequired) return false;
    return switch (mode) {
      GameMode.nameOrder => character == nextLetter,
      GameMode.challenge => remainingLetters.contains(character),
      GameMode.random15 => character == nextLetter,
    };
  }
}
