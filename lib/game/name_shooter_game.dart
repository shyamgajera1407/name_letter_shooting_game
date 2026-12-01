import 'dart:math';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../app/theme/arcade_colors.dart';
import '../domain/game_rules.dart';
import '../domain/name_normalizer.dart';
import '../domain/score_calculator.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import 'components/bullet_tracer.dart';
import 'components/floating_score.dart';
import 'components/hit_particles.dart';
import 'components/letter_target.dart';
import 'components/muzzle_flash.dart';
import 'game_config.dart';
import 'game_state.dart';
import 'systems/difficulty_scaler.dart';

/// Flame gameplay: randomized A–Z targets, direct tap-to-shoot arcade mechanics,
/// and distinct Game Modes ('nameOrder' and 'random15').
class NameShooterGame extends FlameGame with TapCallbacks {
  String playerName;
  String gameMode;
  bool isDark;
  String difficulty;

  final void Function(int score, int combo)? onScoreChanged;
  final void Function(int lives)? onLivesChanged;
  final void Function(int shotsRemaining, int totalShots)? onShotsChanged;
  final void Function(int currentIndex, List<String> collectedLetters)?
  onProgressChanged;
  final void Function(String currentTargetLetter)? onCurrentTargetChanged;
  final void Function(int round)? onRoundChanged;
  final void Function(int score, double accuracy, int correct, int wrong)?
  onVictory;
  final void Function(
    int score,
    double accuracy,
    int correct,
    int wrong,
    int round,
  )?
  onGameOver;
  final void Function(Vector2 tapPosition)? onShotFired;

  GameLifecycleState gameState = GameLifecycleState.ready;
  late List<String> targetLetters;
  final List<String> collectedLetters = [];
  final List<LetterTarget> _activeTargets = [];
  final Random _random = Random();

  String currentRandomTargetLetter = 'A';
  int currentTargetIndex = 0;
  int score = 0;
  int combo = 0;
  late int lives;
  int correctShots = 0;
  int wrongShots = 0;
  int round = 1;
  int shotsRemaining = 15;
  static const int totalShots15 = 15;

  double _spawnTimer = 0;
  double _nextSpawnDelay = 1.0;
  double _cooldownRemaining = 0;
  double _roundTransitionRemaining = 0;
  bool _resultReported = false;

  NameShooterGame({
    required this.playerName,
    this.gameMode = 'nameOrder',
    this.isDark = true,
    this.difficulty = 'normal',
    this.onScoreChanged,
    this.onLivesChanged,
    this.onShotsChanged,
    this.onProgressChanged,
    this.onCurrentTargetChanged,
    this.onRoundChanged,
    this.onVictory,
    this.onGameOver,
    this.onShotFired,
  }) {
    lives = DifficultyScaler.startingLives(difficulty);
  }

  bool get isRandom15 => gameMode == 'random15';

  @override
  Color backgroundColor() => Colors.transparent;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    targetLetters = NameNormalizer.extractTargetLetters(playerName).split('');
    if (targetLetters.isEmpty) targetLetters = ['P', 'L', 'A', 'Y', 'E', 'R'];
    if (isRandom15) {
      _pickNextRandomTarget();
    }
    gameState = GameLifecycleState.playing;
    _initialSpawn();
  }

  void _pickNextRandomTarget() {
    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    currentRandomTargetLetter = alphabet[_random.nextInt(alphabet.length)];
    onCurrentTargetChanged?.call(currentRandomTargetLetter);
  }

  void _initialSpawn() {
    if (isRandom15) {
      // In 15 shots mode, spawn target letter + other random decoy letters
      _createTarget(currentRandomTargetLetter, true);
      while (_activeTargets.length < 6) {
        _spawnRandomDecoyTarget();
      }
    } else {
      _spawnRequiredTarget();
      while (_activeTargets.length < 5) {
        _spawnDecoyTarget();
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (gameState == GameLifecycleState.roundTransition) {
      _roundTransitionRemaining -= dt;
      if (_roundTransitionRemaining <= 0) _beginNextRound();
      return;
    }
    if (gameState != GameLifecycleState.playing) return;

    _cooldownRemaining = max(0, _cooldownRemaining - dt);
    _spawnTimer += dt;

    final targetLimit = isRandom15 ? 6 : 5;
    if (_spawnTimer >= _nextSpawnDelay && _activeTargets.length < targetLimit) {
      _spawnTimer = 0;
      _nextSpawnDelay = 1.0 + _random.nextDouble() * 0.6;
      if (isRandom15) {
        final hasTarget = _activeTargets.any(
          (t) => !t.isDestroyed && t.character == currentRandomTargetLetter,
        );
        if (!hasTarget) {
          _createTarget(currentRandomTargetLetter, true);
        } else {
          _spawnRandomDecoyTarget();
        }
      } else {
        final hasRequired = _activeTargets.any(_isCurrentlyValidTarget);
        if (!hasRequired) {
          _spawnRequiredTarget();
        } else {
          _spawnDecoyTarget();
        }
      }
    }
  }

  bool _isCurrentlyValidTarget(LetterTarget target) {
    if (target.isDestroyed) return false;
    if (isRandom15) {
      return target.character == currentRandomTargetLetter;
    }

    final nextLetter = currentTargetIndex < targetLetters.length
        ? targetLetters[currentTargetIndex]
        : null;
    return GameRules.isCorrectTarget(
      isRequired: target.isTarget,
      character: target.character,
      mode: GameMode.nameOrder,
      nextLetter: nextLetter,
      remainingLetters: _remainingLetters,
    );
  }

  List<String> get _remainingLetters {
    final remaining = List<String>.from(targetLetters);
    for (final letter in collectedLetters) {
      remaining.remove(letter);
    }
    return remaining;
  }

  void _spawnRequiredTarget() {
    if (currentTargetIndex < targetLetters.length) {
      _createTarget(targetLetters[currentTargetIndex], true);
    }
  }

  void _spawnRandomDecoyTarget() {
    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    String character;
    do {
      character = alphabet[_random.nextInt(alphabet.length)];
    } while (character == currentRandomTargetLetter);
    _createTarget(character, false);
  }

  void _spawnDecoyTarget() {
    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    String character;
    final valid = <String>[
      if (currentTargetIndex < targetLetters.length)
        targetLetters[currentTargetIndex],
    ];
    do {
      character = alphabet[_random.nextInt(alphabet.length)];
    } while (valid.contains(character));
    _createTarget(character, false);
  }

  void _createTarget(String character, bool isRequired) {
    final width = max(size.x, 360.0);
    final height = max(size.y, 640.0);
    const radius = 32.0; // Comfortable mobile touch target
    const minX = radius + 16;
    final maxX = max(minX, width - radius - 16);
    const minY = radius + 112;
    final maxY = max(minY, height - radius - 190);

    Vector2 position = Vector2.zero();
    var placed = false;
    for (var attempt = 0; attempt < 12; attempt++) {
      position = Vector2(
        minX + _random.nextDouble() * (maxX - minX),
        minY + _random.nextDouble() * (maxY - minY),
      );
      if (_activeTargets.every(
        (target) => (target.position - position).length >= radius * 2.2,
      )) {
        placed = true;
        break;
      }
    }
    if (!placed && _activeTargets.isNotEmpty) return;

    final angle = _random.nextDouble() * 2 * pi;

    // Fast arcade movement speed scaled by difficulty, round, and target type
    final speed = DifficultyScaler.randomizedTargetSpeed(
      difficulty: difficulty,
      round: round,
      randomFactor: _random.nextDouble(),
      isDecoy: !isRequired,
      isRandomMode: isRandom15,
    );

    final color = isRandom15
        ? (isRequired ? ArcadeColors.accentCyan : ArcadeColors.accentPurple)
        : (isRequired
              ? ArcadeColors.accentCyan
              : (_random.nextBool()
                    ? ArcadeColors.accentPurple
                    : ArcadeColors.accentAmber));

    final target = LetterTarget(
      character: character,
      isTarget: isRequired,
      position: position,
      velocity: Vector2(cos(angle) * speed, sin(angle) * speed),
      color: color,
      isDark: isDark,
      radius: radius,
    );
    _activeTargets.add(target);
    add(target);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (gameState != GameLifecycleState.playing) return;
    _handleDirectShoot(event.localPosition);
  }

  /// Direct tap-to-shoot method: called directly on screen tap.
  void _handleDirectShoot(Vector2 tapPos) {
    if (gameState != GameLifecycleState.playing) return;

    final barrelPos = Vector2(size.x / 2, size.y - 80);
    onShotFired?.call(tapPos);

    // Find if user tapped directly on or near any active target
    LetterTarget? hitTarget;
    double closestDist = double.infinity;

    for (final target in _activeTargets) {
      if (!target.isDestroyed && target.containsTap(tapPos)) {
        final dist = (target.position - tapPos).length;
        if (dist < closestDist) {
          closestDist = dist;
          hitTarget = target;
        }
      }
    }

    final isCorrect = hitTarget != null && _isCurrentlyValidTarget(hitTarget);

    // Muzzle flash at gun barrel
    add(MuzzleFlashComponent(position: barrelPos, isMiss: !isCorrect));
    // Projectile tracer to tap position
    add(BulletTracerComponent(from: barrelPos, to: tapPos, isMiss: !isCorrect));

    if (isRandom15) {
      // 15 Shots Challenge Mode logic:
      // Player must hit the specific designated target letter (A = A right, K = B wrong)
      shotsRemaining--;
      onShotsChanged?.call(shotsRemaining, totalShots15);

      if (isCorrect) {
        // Correct target hit!
        _removeTarget(hitTarget);
        correctShots++;
        combo++;
        score += GameConfig.pointsPerCorrectShot;
        add(HitParticlesComponent(center: hitTarget.position));
        add(
          FloatingScoreComponent(
            text: '+${GameConfig.pointsPerCorrectShot}',
            position: hitTarget.position,
            textColor: ArcadeColors.accentEmerald,
          ),
        );
        AudioService.playHit();
        HapticService.heavyImpact();
        onScoreChanged?.call(score, combo);

        // Pick next random target letter
        _pickNextRandomTarget();
        _createTarget(currentRandomTargetLetter, true);
      } else {
        // Wrong letter hit or shot into empty space!
        wrongShots++;
        combo = 0;
        AudioService.playMiss();
        HapticService.errorVibration();
        onScoreChanged?.call(score, combo);
        add(
          FloatingScoreComponent(
            text: hitTarget == null
                ? 'MISSED!'
                : 'WRONG! TARGET: $currentRandomTargetLetter',
            position: hitTarget?.position ?? tapPos,
            textColor: ArcadeColors.accentRose,
          ),
        );
      }

      if (shotsRemaining <= 0) {
        _trigger15ShotsComplete();
      }
      return;
    }

    // Name Order Mode logic
    if (isCorrect) {
      _handleHitSuccess(hitTarget);
    } else {
      _handleHitMiss(hitTarget, tapPos);
    }
  }

  void _handleHitSuccess(LetterTarget target) {
    _removeTarget(target);
    correctShots++;
    combo++;
    score += GameConfig.pointsPerCorrectShot;
    add(HitParticlesComponent(center: target.position));
    add(
      FloatingScoreComponent(
        text: '+${GameConfig.pointsPerCorrectShot}',
        position: target.position,
        textColor: ArcadeColors.accentEmerald,
      ),
    );
    AudioService.playHit();
    HapticService.heavyImpact();
    collectedLetters.add(target.character);
    currentTargetIndex++;
    onProgressChanged?.call(currentTargetIndex, List.from(collectedLetters));
    onScoreChanged?.call(score, combo);

    if (collectedLetters.length >= targetLetters.length) {
      _triggerVictory();
    } else if (!_activeTargets.any(_isCurrentlyValidTarget)) {
      _spawnRequiredTarget();
    }
  }

  void _handleHitMiss(LetterTarget? target, Vector2 tapPosition) {
    wrongShots++;
    combo = 0;
    lives = max(0, lives - 1);
    AudioService.playMiss();
    HapticService.errorVibration();
    onLivesChanged?.call(lives);
    onScoreChanged?.call(score, combo);
    add(
      FloatingScoreComponent(
        text: target == null ? 'MISSED! -1 LIFE' : 'WRONG LETTER -1 LIFE',
        position: target?.position ?? tapPosition,
        textColor: ArcadeColors.accentRose,
      ),
    );
    if (lives <= 0) _triggerGameOver();
  }

  void _removeTarget(LetterTarget target) {
    target.isDestroyed = true;
    target.removeFromParent();
    _activeTargets.remove(target);
  }

  void onTargetExpired(LetterTarget target) {
    _activeTargets.remove(target);
  }

  void _triggerVictory() {
    if (gameState != GameLifecycleState.playing) return;
    gameState = GameLifecycleState.roundTransition;
    _roundTransitionRemaining = 1.25;
    onVictory?.call(
      score,
      ScoreCalculator.calculateAccuracy(
        correctShots: correctShots,
        wrongShots: wrongShots,
      ),
      correctShots,
      wrongShots,
    );
  }

  void _trigger15ShotsComplete() {
    if (_resultReported || gameState == GameLifecycleState.gameOver) return;
    _resultReported = true;
    gameState = GameLifecycleState.gameOver;
    onVictory?.call(
      score,
      ScoreCalculator.calculateAccuracy(
        correctShots: correctShots,
        wrongShots: wrongShots,
      ),
      correctShots,
      wrongShots,
    );
  }

  void _beginNextRound() {
    round++;
    currentTargetIndex = 0;
    collectedLetters.clear();
    for (final target in List<LetterTarget>.from(_activeTargets)) {
      _removeTarget(target);
    }
    _initialSpawn();
    gameState = GameLifecycleState.playing;
    onRoundChanged?.call(round);
    onProgressChanged?.call(currentTargetIndex, const []);
  }

  void _triggerGameOver() {
    if (_resultReported || gameState == GameLifecycleState.gameOver) return;
    _resultReported = true;
    gameState = GameLifecycleState.gameOver;
    onGameOver?.call(
      score,
      ScoreCalculator.calculateAccuracy(
        correctShots: correctShots,
        wrongShots: wrongShots,
      ),
      correctShots,
      wrongShots,
      round,
    );
  }

  void pauseGame() {
    if (gameState == GameLifecycleState.paused ||
        gameState == GameLifecycleState.gameOver) {
      return;
    }
    gameState = GameLifecycleState.paused;
    pauseEngine();
  }

  void resumeGame() {
    if (gameState != GameLifecycleState.paused) return;
    gameState = _roundTransitionRemaining > 0
        ? GameLifecycleState.roundTransition
        : GameLifecycleState.playing;
    resumeEngine();
  }

  void restartGame() {
    score = combo = correctShots = wrongShots = 0;
    lives = DifficultyScaler.startingLives(difficulty);
    round = 1;
    shotsRemaining = totalShots15;
    currentTargetIndex = 0;
    _spawnTimer = _cooldownRemaining = _roundTransitionRemaining = 0;
    _nextSpawnDelay = 1.0;
    _resultReported = false;
    collectedLetters.clear();
    for (final target in List<LetterTarget>.from(_activeTargets)) {
      _removeTarget(target);
    }
    gameState = GameLifecycleState.playing;
    resumeEngine();
    onScoreChanged?.call(score, combo);
    onLivesChanged?.call(lives);
    onShotsChanged?.call(shotsRemaining, totalShots15);
    onProgressChanged?.call(currentTargetIndex, const []);
    onRoundChanged?.call(round);
    if (isRandom15) {
      _pickNextRandomTarget();
    }
    _initialSpawn();
  }
}
