import 'package:flutter/material.dart';

import '../screens/game/game_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/registration/registration_screen.dart';
import '../screens/result/result_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../services/theme_service.dart';
import 'app_routes.dart';
import 'theme/arcade_theme.dart';

/// Root application widget for Name Shooter.
/// Listens to ThemeService for reactive Light/Dark theme switching.
class NameShooterApp extends StatelessWidget {
  final bool hasProfile;

  const NameShooterApp({super.key, required this.hasProfile});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.themeModeNotifier,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: 'Name Shooter',
          debugShowCheckedModeBanner: false,
          theme: ArcadeTheme.lightTheme,
          darkTheme: ArcadeTheme.darkTheme,
          themeMode: themeMode,
          initialRoute: hasProfile ? AppRoutes.home : AppRoutes.registration,
          routes: {
            AppRoutes.registration: (context) => const RegistrationScreen(),
            AppRoutes.home: (context) => const HomeScreen(),
            AppRoutes.game: (context) => const GameScreen(),
            AppRoutes.result: (context) => const ResultScreen(),
            AppRoutes.history: (context) => const HistoryScreen(),
            AppRoutes.settings: (context) => const SettingsScreen(),
          },
        );
      },
    );
  }
}
