/// Calculation skeleton for game scoring and accuracy formulas.
class ScoreCalculator {
  ScoreCalculator._();

  static double calculateAccuracy({
    required int correctShots,
    required int wrongShots,
  }) {
    final shots = correctShots + wrongShots;
    if (shots <= 0) return 0.0;
    return (correctShots / shots) * 100;
  }
}
