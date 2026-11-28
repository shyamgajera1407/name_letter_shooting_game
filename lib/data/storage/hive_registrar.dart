import 'package:hive_ce_flutter/hive_flutter.dart';

import 'hive_boxes.dart';

/// Centralized registrar for Hive CE initialization and box registration.
class HiveRegistrar {
  HiveRegistrar._();

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(HiveBoxes.playerBox);
    await Hive.openBox(HiveBoxes.settingsBox);
    await Hive.openBox(HiveBoxes.scoreBox);
    await Hive.openBox(HiveBoxes.historyBox);
    await Hive.openBox(HiveBoxes.achievementBox);
  }
}
