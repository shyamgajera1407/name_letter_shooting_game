/// Central difficulty curves shared by target motion and session setup.
class DifficultyScaler {
  DifficultyScaler._();

  static int startingLives(String difficulty) => switch (difficulty) {
    'easy' => 5,
    'hard' => 2,
    _ => 3,
  };

  static double targetSpeed({required String difficulty, required int round}) {
    final (initial, maximum) = switch (difficulty) {
      'easy' => (70.0, 130.0),
      'hard' => (135.0, 250.0),
      _ => (100.0, 190.0),
    };
    return (initial + (round - 1).clamp(0, 20) * 10).clamp(initial, maximum);
  }

  static int maxLivesCap(String difficulty) => startingLives(difficulty) + 2;

  static int maxBombsForRound(int round) {
    if (round <= 1) return 1;
    if (round <= 3) return 2;
    return 3;
  }

  /// Computes a fast, randomized target speed (px/s) scaled by difficulty,
  /// round, target role (decoy vs required), and game mode.
  static double randomizedTargetSpeed({
    required String difficulty,
    required int round,
    required double randomFactor,
    bool isDecoy = false,
    bool isRandomMode = false,
  }) {
    final base = targetSpeed(difficulty: difficulty, round: round);
    final modeMultiplier = isRandomMode ? 2.1 : 1.85;
    final decoyBoost = isDecoy ? 1.15 : 1.0;
    final minSpeed = (base * modeMultiplier * decoyBoost).clamp(120.0, 420.0);
    final maxSpeed = (minSpeed * 1.35).clamp(minSpeed, 420.0);
    final t = randomFactor.clamp(0.0, 1.0);
    return minSpeed + t * (maxSpeed - minSpeed);
  }
}
