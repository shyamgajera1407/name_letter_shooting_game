import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service to manage and persist Light/Dark theme mode via SharedPreferences.
class ThemeService {
  ThemeService._();

  static const String _themeKey = 'app_theme_mode';
  static final ValueNotifier<ThemeMode> themeModeNotifier =
      ValueNotifier<ThemeMode>(ThemeMode.dark);

  /// Initializes theme mode from SharedPreferences. Defaults to dark.
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString(_themeKey);
    if (savedTheme == 'light') {
      themeModeNotifier.value = ThemeMode.light;
    } else {
      themeModeNotifier.value = ThemeMode.dark;
    }
  }

  /// Returns current theme mode.
  static ThemeMode get currentTheme => themeModeNotifier.value;

  /// Whether current theme is dark mode.
  static bool get isDark => themeModeNotifier.value == ThemeMode.dark;

  /// Sets and persists theme mode to SharedPreferences.
  static Future<void> setThemeMode(ThemeMode mode) async {
    themeModeNotifier.value = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _themeKey,
      mode == ThemeMode.light ? 'light' : 'dark',
    );
  }

  /// Toggles between light and dark mode.
  static Future<void> toggleTheme() async {
    final nextMode = themeModeNotifier.value == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setThemeMode(nextMode);
  }
}
