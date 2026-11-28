import 'package:hive_ce_flutter/hive_flutter.dart';

import '../models/player_profile.dart';
import '../storage/hive_boxes.dart';

/// Repository interface for player profile storage.
abstract class PlayerRepository {
  Future<PlayerProfile?> getProfile();
  Future<void> saveProfile(PlayerProfile profile);
  Future<void> deleteProfile();
}

/// Hive CE backed implementation of [PlayerRepository].
class HivePlayerRepository implements PlayerRepository {
  static const String _profileKey = 'current_profile';

  Box? get _box => Hive.isBoxOpen(HiveBoxes.playerBox)
      ? Hive.box(HiveBoxes.playerBox)
      : null;

  @override
  Future<PlayerProfile?> getProfile() async {
    final box = _box;
    if (box == null) return null;
    final data = box.get(_profileKey);
    if (data == null) return null;
    if (data is Map) {
      return PlayerProfile.fromMap(data);
    }
    return null;
  }

  @override
  Future<void> saveProfile(PlayerProfile profile) async {
    final box = _box;
    if (box == null) return;
    await box.put(_profileKey, profile.toMap());
  }

  @override
  Future<void> deleteProfile() async {
    final box = _box;
    if (box == null) return;
    await box.delete(_profileKey);
  }
}
