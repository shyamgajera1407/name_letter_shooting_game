/// Game configuration constants and tuning parameters skeleton.
class GameConfig {
  GameConfig._();

  static const int maxActiveTargets = 15;
  static const int startingLives = 3;
  static const int pointsPerCorrectShot = 10;
  static const int pointsPerGoldStar = 25;
  static const int roundClearBonus = 50;
  static const double fireCooldownSeconds = 0.25;
  static const double minTargetVisibleTime = 3.0;
  static const double maxTargetVisibleTime = 4.0;
  static const double minRespawnDelay = 4.0;
  static const double maxRespawnDelay = 5.0;
}
