/// Game result history model.
class GameResult {
  final String id;
  final DateTime playedAt;
  final int score;
  final int bestScoreAtTime;
  final double accuracy;
  final int correctShots;
  final int wrongShots;
  final int roundReached;
  final String completedName;

  const GameResult({
    required this.id,
    required this.playedAt,
    required this.score,
    required this.bestScoreAtTime,
    required this.accuracy,
    required this.correctShots,
    required this.wrongShots,
    required this.roundReached,
    required this.completedName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'playedAt': playedAt.toIso8601String(),
      'score': score,
      'bestScoreAtTime': bestScoreAtTime,
      'accuracy': accuracy,
      'correctShots': correctShots,
      'wrongShots': wrongShots,
      'roundReached': roundReached,
      'completedName': completedName,
    };
  }

  factory GameResult.fromMap(Map<dynamic, dynamic> map) {
    return GameResult(
      id: map['id'] as String? ?? '',
      playedAt: map['playedAt'] != null
          ? DateTime.tryParse(map['playedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      score: map['score'] as int? ?? 0,
      bestScoreAtTime: map['bestScoreAtTime'] as int? ?? 0,
      accuracy: (map['accuracy'] as num?)?.toDouble() ?? 0.0,
      correctShots: map['correctShots'] as int? ?? 0,
      wrongShots: map['wrongShots'] as int? ?? 0,
      roundReached: map['roundReached'] as int? ?? 1,
      completedName: map['completedName'] as String? ?? '',
    );
  }
}
