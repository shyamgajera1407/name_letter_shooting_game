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
}
