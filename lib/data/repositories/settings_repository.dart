import 'package:hive_ce_flutter/hive_flutter.dart';

import '../models/game_settings.dart';
import '../storage/hive_boxes.dart';

/// Repository interface for game settings storage.
abstract class SettingsRepository {
  Future<GameSettings> getSettings();
  Future<void> saveSettings(GameSettings settings);
}

/// Hive CE implementation of [SettingsRepository].
class HiveSettingsRepository implements SettingsRepository {
  static const String _settingsKey = 'game_settings';

  Box? get _box => Hive.isBoxOpen(HiveBoxes.settingsBox)
      ? Hive.box(HiveBoxes.settingsBox)
      : null;

  @override
  Future<GameSettings> getSettings() async {
    final box = _box;
    if (box == null) return const GameSettings();
    final data = box.get(_settingsKey);
    if (data is Map) {
      return GameSettings.fromMap(data);
    }
    return const GameSettings();
  }

  @override
  Future<void> saveSettings(GameSettings settings) async {
    final box = _box;
    if (box == null) return;
    await box.put(_settingsKey, settings.toMap());
  }
}
