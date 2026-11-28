/// Game settings data model.
class GameSettings {
  final bool soundEnabled;
  final bool musicEnabled;
  final bool vibrationEnabled;
  final String difficulty;
  final String gameMode;
  final bool directTapShooting;

  const GameSettings({
    this.soundEnabled = true,
    this.musicEnabled = true,
    this.vibrationEnabled = true,
    this.difficulty = 'normal',
    this.gameMode = 'nameOrder',
    this.directTapShooting = false,
  });

  GameSettings copyWith({
    bool? soundEnabled,
    bool? musicEnabled,
    bool? vibrationEnabled,
    String? difficulty,
    String? gameMode,
    bool? directTapShooting,
  }) {
    return GameSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      difficulty: difficulty ?? this.difficulty,
      gameMode: gameMode ?? this.gameMode,
      directTapShooting: directTapShooting ?? this.directTapShooting,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'soundEnabled': soundEnabled,
      'musicEnabled': musicEnabled,
      'vibrationEnabled': vibrationEnabled,
      'difficulty': difficulty,
      'gameMode': gameMode,
      'directTapShooting': directTapShooting,
    };
  }

  factory GameSettings.fromMap(Map<dynamic, dynamic> map) {
    return GameSettings(
      soundEnabled: map['soundEnabled'] as bool? ?? true,
      musicEnabled: map['musicEnabled'] as bool? ?? true,
      vibrationEnabled: map['vibrationEnabled'] as bool? ?? true,
      difficulty: map['difficulty'] as String? ?? 'normal',
      gameMode: map['gameMode'] as String? ?? 'nameOrder',
      directTapShooting: map['directTapShooting'] as bool? ?? false,
    );
  }
}
