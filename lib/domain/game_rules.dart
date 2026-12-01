/// Game mode and shot validation rules.
enum GameMode { nameOrder, challenge, random15, bombSurvival }

/// Distinct target archetypes so special targets are identified by game logic
/// and shape/icon, not color alone.
enum TargetKind { letter, goldStar, goldShield, redBomb }

class GameRules {
  GameRules._();

  static bool isCorrectTarget({
    required bool isRequired,
    required String character,
    required GameMode mode,
    required String? nextLetter,
    required List<String> remainingLetters,
    TargetKind kind = TargetKind.letter,
  }) {
    if (kind == TargetKind.goldStar || kind == TargetKind.goldShield) {
      return true;
    }
    if (kind == TargetKind.redBomb) {
      return false;
    }
    if (!isRequired) return false;
    return switch (mode) {
      GameMode.nameOrder || GameMode.bombSurvival => character == nextLetter,
      GameMode.challenge => remainingLetters.contains(character),
      GameMode.random15 => character == nextLetter,
    };
  }
}
