import 'package:flutter/services.dart';

import '../data/repositories/settings_repository.dart';

/// Haptic feedback wrapper service with preference check.
class HapticService {
  HapticService._();

  static final _settingsRepository = HiveSettingsRepository();

  static Future<void> lightImpact() async {
    try {
      final settings = await _settingsRepository.getSettings();
      if (!settings.vibrationEnabled) return;
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  static Future<void> mediumImpact() async {
    try {
      final settings = await _settingsRepository.getSettings();
      if (!settings.vibrationEnabled) return;
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  static Future<void> heavyImpact() async {
    try {
      final settings = await _settingsRepository.getSettings();
      if (!settings.vibrationEnabled) return;
      await HapticFeedback.heavyImpact();
    } catch (_) {}
  }

  static Future<void> errorVibration() async {
    try {
      final settings = await _settingsRepository.getSettings();
      if (!settings.vibrationEnabled) return;
      await HapticFeedback.vibrate();
    } catch (_) {}
  }
}
