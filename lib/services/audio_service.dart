import 'dart:async';

import 'package:flame_audio/flame_audio.dart';

import '../data/repositories/settings_repository.dart';

/// Audio service with synchronous in-memory flag for instantaneous sound playback.
class AudioService {
  AudioService._();

  static final _settingsRepository = HiveSettingsRepository();
  static bool soundEnabled = true;
  static bool _gameSessionActive = false;
  static bool _initialized = false;

  static Future<void> init() async {
    try {
      final settings = await _settingsRepository.getSettings();
      soundEnabled = settings.soundEnabled;
      if (!_initialized) {
        await FlameAudio.audioCache.loadAll([
          'shoot_done.wav',
          'dont_tuch.wav',
        ]);
        _initialized = true;
      }
    } catch (_) {
      // Silent fallback
    }
  }

  static void updateSoundEnabled(bool enabled) {
    soundEnabled = enabled;
  }

  /// Sound effects are deliberately scoped to an active gameplay screen.
  static void setGameSessionActive(bool active) {
    _gameSessionActive = active;
  }

  static void playHit() {
    if (!soundEnabled || !_gameSessionActive) return;
    try {
      unawaited(
        FlameAudio.play(
          'shoot_done.wav',
        ).then<void>((_) {}, onError: (Object error, StackTrace stackTrace) {}),
      );
    } catch (_) {
      // Silent fallback
    }
  }

  static void playMiss() {
    if (!soundEnabled || !_gameSessionActive) return;
    try {
      unawaited(
        FlameAudio.play(
          'dont_tuch.wav',
        ).then<void>((_) {}, onError: (Object error, StackTrace stackTrace) {}),
      );
    } catch (_) {
      // Silent fallback
    }
  }
}
