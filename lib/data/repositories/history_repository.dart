import 'package:hive_ce_flutter/hive_flutter.dart';

import '../models/game_result.dart';
import '../storage/hive_boxes.dart';

/// Repository interface for game history records.
abstract class HistoryRepository {
  Future<List<GameResult>> getHistory();
  Future<void> addResult(GameResult result);
  Future<int> getBestScore();
  Future<int> getTotalGames();
  Future<void> clearHistory();
}

/// Hive CE implementation of [HistoryRepository].
class HiveHistoryRepository implements HistoryRepository {
  Box? get _historyBox => Hive.isBoxOpen(HiveBoxes.historyBox)
      ? Hive.box(HiveBoxes.historyBox)
      : null;
  Box? get _scoreBox =>
      Hive.isBoxOpen(HiveBoxes.scoreBox) ? Hive.box(HiveBoxes.scoreBox) : null;

  @override
  Future<List<GameResult>> getHistory() async {
    final box = _historyBox;
    if (box == null) return [];
    final list = box.get('matches');
    if (list is List) {
      return list.map((e) => GameResult.fromMap(e as Map)).toList();
    }
    return [];
  }

  @override
  Future<void> addResult(GameResult result) async {
    final box = _historyBox;
    if (box == null) return;
    final list = await getHistory();
    list.insert(0, result);
    if (list.length > 100) {
      list.removeRange(100, list.length);
    }
    await box.put('matches', list.map((e) => e.toMap()).toList());

    final scoreB = _scoreBox;
    if (scoreB != null) {
      final currentBest = await getBestScore();
      if (result.score > currentBest) {
        await scoreB.put('high_score', result.score);
      }
      final total = await getTotalGames();
      await scoreB.put('total_games', total + 1);
    }
  }

  @override
  Future<int> getBestScore() async {
    final box = _scoreBox;
    if (box == null) return 0;
    return (box.get('high_score') as int?) ?? 0;
  }

  @override
  Future<int> getTotalGames() async {
    final box = _scoreBox;
    if (box == null) return 0;
    return (box.get('total_games') as int?) ?? 0;
  }

  @override
  Future<void> clearHistory() async {
    await _historyBox?.clear();
    await _scoreBox?.clear();
  }
}
