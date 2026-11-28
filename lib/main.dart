import 'package:flutter/material.dart';

import 'app/app.dart';
import 'data/repositories/player_repository.dart';
import 'data/storage/hive_registrar.dart';
import 'services/theme_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive CE local persistence
  await HiveRegistrar.init();

  // Initialize Theme preference via SharedPreferences
  await ThemeService.init();

  // Determine initial launch state
  final playerRepo = HivePlayerRepository();
  final profile = await playerRepo.getProfile();
  final hasProfile = profile != null && profile.normalizedName.isNotEmpty;

  runApp(NameShooterApp(hasProfile: hasProfile));
}
