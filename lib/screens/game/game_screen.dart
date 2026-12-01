import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';

import '../../app/app_routes.dart';
import '../../app/theme/arcade_colors.dart';
import '../../data/models/game_result.dart';
import '../../data/models/game_settings.dart';
import '../../data/models/player_profile.dart';
import '../../data/repositories/history_repository.dart';
import '../../data/repositories/player_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../game/name_shooter_game.dart';
import '../../game/game_state.dart';
import '../../game/systems/difficulty_scaler.dart';
import '../../services/audio_service.dart';

/// Full interactive arcade gameplay screen.
/// Features instant launch, ultra-visible firing tracer, dynamic aiming gun,
/// and celebration animation neatly contained inside the victory box.
class GameScreen extends StatefulWidget {
  final String? initialMode;

  const GameScreen({super.key, this.initialMode});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final _playerRepository = HivePlayerRepository();
  final _historyRepository = HiveHistoryRepository();
  final _settingsRepository = HiveSettingsRepository();

  PlayerProfile? _profile;
  GameSettings _settings = const GameSettings();
  String _gameMode = 'nameOrder';

  NameShooterGame? _game;

  // In-game reactive HUD states
  int _score = 0;
  int _combo = 0;
  int _lives = 3;
  int _startingLives = 3;
  int _roundReached = 1;
  int _shotsRemaining = 15;
  int _currentIndex = 0;
  String _currentTargetLetter = 'A';
  List<String> _targetLetters = ['P', 'L', 'A', 'Y', 'E', 'R'];
  List<String> _collectedLetters = [];

  // Gun firing recoil & tilt animation
  late AnimationController _recoilController;
  late Animation<double> _recoilAnimation;
  double _gunAimAngle = 0.0;

  // Full-screen celebration background trigger
  bool _modeInitialized = false;
  bool _pausedForAppLifecycle = false;
  String? _roundBannerText;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (!_modeInitialized) {
      _modeInitialized = true;
      final routeMode = ModalRoute.of(context)?.settings.arguments as String?;
      final requestedMode = widget.initialMode ?? routeMode ?? 'nameOrder';
      final mode = requestedMode;
      _gameMode = mode;
      if (_game != null) {
        _game!.gameMode = mode;
        _game!.isDark = isDark;
      }
    } else if (_game != null) {
      _game!.isDark = isDark;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AudioService.setGameSessionActive(true);
    AudioService.init();

    _recoilController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
    );
    _recoilAnimation = Tween<double>(begin: 0.0, end: -14.0).animate(
      CurvedAnimation(parent: _recoilController, curve: Curves.easeOutQuad),
    );

    _initGameImmediately();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _game?.pauseGame();
    AudioService.setGameSessionActive(false);
    _recoilController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      final gameState = _game?.gameState;
      _pausedForAppLifecycle =
          gameState == GameLifecycleState.playing ||
          gameState == GameLifecycleState.roundTransition;
      if (_pausedForAppLifecycle) _game?.pauseGame();
    } else if (state == AppLifecycleState.resumed && _pausedForAppLifecycle) {
      _pausedForAppLifecycle = false;
      _game?.resumeGame();
    }
  }

  void _initGameImmediately() {
    final requestedMode = widget.initialMode ?? 'nameOrder';
    final mode = requestedMode;
    _gameMode = mode;

    _game = NameShooterGame(
      playerName: 'PLAYER',
      gameMode: mode,
      isDark: true,
      difficulty: _settings.difficulty,
      onScoreChanged: (score, combo) {
        if (mounted) {
          setState(() {
            _score = score;
            _combo = combo;
          });
        }
      },
      onLivesChanged: (lives) {
        if (mounted) {
          setState(() {
            _lives = lives;
          });
        }
      },
      onShotsChanged: (remaining, total) {
        if (mounted) {
          setState(() {
            _shotsRemaining = remaining;
          });
        }
      },
      onProgressChanged: (currentIndex, collected) {
        if (mounted) {
          setState(() {
            _currentIndex = currentIndex;
            _collectedLetters = List.from(collected);
          });
        }
      },
      onCurrentTargetChanged: (targetLetter) {
        if (mounted) {
          setState(() {
            _currentTargetLetter = targetLetter;
          });
        }
      },
      onVictory: _handleVictory,
      onRoundChanged: (round) {
        if (mounted) {
          setState(() {
            _roundReached = round;
            _roundBannerText = null;
          });
        }
      },
      onRoundTransition: (nextRound, bonusPoints) {
        if (mounted) {
          setState(() {
            _roundBannerText = 'ROUND $nextRound!  +$bonusPoints BONUS';
          });
        }
      },
      onGameOver: _handleGameOver,
      onShotFired: _triggerRecoil,
    );

    // Asynchronously load saved profile & settings without blocking UI
    _loadGameProfile();
  }

  Future<void> _loadGameProfile() async {
    final profile = await _playerRepository.getProfile();
    final settings = await _settingsRepository.getSettings();

    if (!mounted) return;

    final routeMode = ModalRoute.of(context)?.settings.arguments as String?;
    final requestedMode = widget.initialMode ?? routeMode ?? _gameMode;
    final mode = requestedMode;

    final name = profile?.displayName ?? 'PLAYER';
    final letters = name
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z]'), '')
        .split('');

    setState(() {
      _profile = profile;
      _settings = settings;
      _gameMode = mode;
      _startingLives = DifficultyScaler.startingLives(settings.difficulty);
      _targetLetters = letters.isNotEmpty
          ? letters
          : ['P', 'L', 'A', 'Y', 'E', 'R'];
    });

    // Update active game with player's actual name and exact game mode
    if (_game != null) {
      _game!.playerName = name;
      _game!.gameMode = mode;
      _game!.difficulty = settings.difficulty;
      _game!.targetLetters = _targetLetters;
      _game!.restartGame();
    }
  }

  void _triggerRecoil(dynamic tapPos) {
    if (!mounted) return;
    if (tapPos != null) {
      final screenW = MediaQuery.of(context).size.width;
      final dx = (tapPos.x as double) - (screenW / 2);
      setState(() {
        _gunAimAngle = (dx / 400).clamp(-0.25, 0.25);
      });
    }
    _recoilController.forward().then((_) {
      if (mounted) _recoilController.reverse();
    });
  }

  void _showInGameSettings() {
    _game?.pauseGame();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Material(
              color: sheetBg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              clipBehavior: Clip.antiAlias,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white24 : Colors.black12,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'MISSION SETTINGS',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.0,
                          color: ArcadeColors.accentCyan,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Sound Effects Switch
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(
                          Icons.volume_up_rounded,
                          color: ArcadeColors.accentCyan,
                        ),
                        title: Text(
                          'Sound Effects',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        value: _settings.soundEnabled,
                        onChanged: (val) async {
                          final newSettings = _settings.copyWith(
                            soundEnabled: val,
                          );
                          AudioService.updateSoundEnabled(val);
                          await _settingsRepository.saveSettings(newSettings);
                          setSheetState(() => _settings = newSettings);
                          setState(() => _settings = newSettings);
                        },
                      ),

                      // Music Switch
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(
                          Icons.music_note_rounded,
                          color: ArcadeColors.accentPurple,
                        ),
                        title: Text(
                          'Background Music',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        value: _settings.musicEnabled,
                        onChanged: (val) async {
                          final newSettings = _settings.copyWith(
                            musicEnabled: val,
                          );
                          await _settingsRepository.saveSettings(newSettings);
                          setSheetState(() => _settings = newSettings);
                          setState(() => _settings = newSettings);
                        },
                      ),

                      // Vibration / Haptics Switch
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(
                          Icons.vibration_rounded,
                          color: ArcadeColors.accentEmerald,
                        ),
                        title: Text(
                          'Phone Vibration',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        value: _settings.vibrationEnabled,
                        onChanged: (val) async {
                          final newSettings = _settings.copyWith(
                            vibrationEnabled: val,
                          );
                          await _settingsRepository.saveSettings(newSettings);
                          setSheetState(() => _settings = newSettings);
                          setState(() => _settings = newSettings);
                        },
                      ),

                      const SizedBox(height: 20),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.pop(sheetContext);
                                setState(() => _roundBannerText = null);
                                _game?.restartGame();
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: ArcadeColors.accentAmber,
                                side: const BorderSide(
                                  color: ArcadeColors.accentAmber,
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              child: Text(
                                'Restart',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(sheetContext);
                                _game?.resumeGame();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ArcadeColors.accentCyan,
                                foregroundColor: const Color(0xFF0B0F19),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              child: Text(
                                'Resume',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          Navigator.of(context)
                              .pushReplacementNamed(AppRoutes.home);
                        },
                        child: Text(
                          'Exit to Home',
                          style: GoogleFonts.poppins(
                            color: ArcadeColors.accentRose,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      _game?.resumeGame();
    });
  }

  Future<void> _handleVictory(
    int finalScore,
    double accuracy,
    int correctShots,
    int wrongShots,
  ) async {
    final bestScore = await _historyRepository.getBestScore();
    final result = GameResult(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      playedAt: DateTime.now(),
      score: finalScore,
      bestScoreAtTime: finalScore > bestScore ? finalScore : bestScore,
      accuracy: accuracy,
      correctShots: correctShots,
      wrongShots: wrongShots,
      roundReached: _roundReached,
      completedName: _profile?.displayName ?? 'PLAYER',
    );
    await _historyRepository.addResult(result);

    if (!mounted) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final borderColor = isDark
        ? const Color(0xFF263352)
        : const Color(0xFFE2E8F0);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: dialogBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Celebration Lottie Animation neatly contained inside dialog box
              SizedBox(
                width: 140,
                height: 120,
                child: Lottie.asset(
                  'assets/images/success_celebration.json',
                  repeat: true,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _gameMode == 'random15'
                    ? 'CHALLENGE COMPLETE!'
                    : 'MISSION SUCCESS!',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  color: ArcadeColors.accentEmerald,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                _gameMode == 'random15'
                    ? '15 shots fired! Targets hit: $correctShots'
                    : 'All name letters destroyed!',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: isDark ? Colors.white70 : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF131B2E)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text(
                          'Score',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                        Text(
                          '$finalScore',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: ArcadeColors.accentAmber,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          'Accuracy',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                        Text(
                          '${accuracy.toStringAsFixed(0)}%',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: ArcadeColors.accentCyan,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(dialogCtx);
                        Navigator.of(context)
                            .pushReplacementNamed(AppRoutes.home);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: textPrimary,
                        side: BorderSide(color: borderColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        'Main Menu',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogCtx);
                        _game?.restartGame();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ArcadeColors.accentCyan,
                        foregroundColor: const Color(0xFF0B0F19),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        'Play Again',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleGameOver(
    int finalScore,
    double accuracy,
    int correctShots,
    int wrongShots,
    int roundReached,
  ) async {
    final bestScore = await _historyRepository.getBestScore();
    final result = GameResult(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      playedAt: DateTime.now(),
      score: finalScore,
      bestScoreAtTime: finalScore > bestScore ? finalScore : bestScore,
      accuracy: accuracy,
      correctShots: correctShots,
      wrongShots: wrongShots,
      roundReached: roundReached,
      completedName: _profile?.displayName ?? 'PLAYER',
    );
    await _historyRepository.addResult(result);

    if (!mounted) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final borderColor = isDark
        ? const Color(0xFF263352)
        : const Color(0xFFE2E8F0);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: dialogBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ArcadeColors.accentRose.withAlpha(30),
                  border: Border.all(
                    color: ArcadeColors.accentRose.withAlpha(120),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.sentiment_very_dissatisfied_rounded,
                  size: 48,
                  color: ArcadeColors.accentRose,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'MISSION FAILED',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.0,
                  color: ArcadeColors.accentRose,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _gameMode == 'bombSurvival'
                    ? 'Out of lives in Round $roundReached! Avoid Red Bombs and shoot Gold Bonuses.'
                    : 'Out of lives! Hit only your name letters in order.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: isDark ? Colors.white70 : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF131B2E)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text(
                          'Score',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                        Text(
                          '$finalScore',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: ArcadeColors.accentAmber,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          'Round',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                        Text(
                          'R$roundReached',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: ArcadeColors.accentPurple,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          'Accuracy',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                        Text(
                          '${accuracy.toStringAsFixed(0)}%',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: ArcadeColors.accentCyan,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(dialogCtx);
                        Navigator.of(context)
                            .pushReplacementNamed(AppRoutes.home);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: textPrimary,
                        side: BorderSide(color: borderColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        'Main Menu',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogCtx);
                        setState(() => _roundBannerText = null);
                        _game?.restartGame();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ArcadeColors.accentRose,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        'Try Again',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopHUD(bool isDark) {
    final hudBg = isDark
        ? const Color(0xFF0F172A).withAlpha(230)
        : Colors.white.withAlpha(240);
    final borderColor = isDark
        ? const Color(0xFF263352)
        : const Color(0xFFCBD5E1);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: hudBg,
        border: Border(bottom: BorderSide(color: borderColor, width: 1.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 50 : 15),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Back Button
              IconButton(
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: textPrimary,
                ),
                onPressed: () {
                  _game?.pauseGame();
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: isDark
                          ? const Color(0xFF0F172A)
                          : Colors.white,
                      title: Text(
                        'Exit Mission?',
                        style: GoogleFonts.poppins(
                          color: textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      content: Text(
                        'Do you want to abandon this mission and return to Home?',
                        style: GoogleFonts.poppins(
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            _game?.resumeGame();
                          },
                          child: Text(
                            'Cancel',
                            style: GoogleFonts.poppins(
                              color: isDark ? Colors.white60 : Colors.black54,
                            ),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            Navigator.of(context)
                                .pushReplacementNamed(AppRoutes.home);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ArcadeColors.accentRose,
                          ),
                          child: Text(
                            'Exit',
                            style: GoogleFonts.poppins(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // Score Counter
              Row(
                children: [
                  Text(
                    'R$_roundReached',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: ArcadeColors.accentCyan,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.emoji_events_rounded,
                    color: ArcadeColors.accentAmber,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$_score',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: textPrimary,
                    ),
                  ),
                  if (_combo > 1) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: ArcadeColors.accentCyan.withAlpha(40),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: ArcadeColors.accentCyan,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '${_combo}x',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: ArcadeColors.accentCyan,
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              // Mode Status: Lives (Hearts) in Name Order / Survival, or Ammo in 15 Shots mode
              if (_gameMode == 'nameOrder' ||
                  _gameMode == 'challenge' ||
                  _gameMode == 'bombSurvival')
                Row(
                  children: List.generate(math.max(_startingLives, _lives), (
                    index,
                  ) {
                    final active = index < _lives;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Icon(
                        active
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: active
                            ? ArcadeColors.accentRose
                            : (isDark ? Colors.white24 : Colors.black26),
                        size: 18,
                      ),
                    );
                  }),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: ArcadeColors.accentPurple.withAlpha(35),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: ArcadeColors.accentPurple,
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.gps_fixed_rounded,
                        size: 14,
                        color: ArcadeColors.accentPurple,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '$_shotsRemaining / 15 SHOTS',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: ArcadeColors.accentPurple,
                        ),
                      ),
                    ],
                  ),
                ),

              // Quick In-Game Settings Button
              IconButton(
                icon: const Icon(
                  Icons.tune_rounded,
                  size: 22,
                  color: ArcadeColors.accentCyan,
                ),
                onPressed: _showInGameSettings,
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Name Letters Target Progress Bar
          if (_gameMode == 'nameOrder' ||
              _gameMode == 'challenge' ||
              _gameMode == 'bombSurvival')
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_targetLetters.length, (index) {
                  final letter = _targetLetters[index];
                  final isCollected = _gameMode == 'challenge'
                      ? _collectedLetters
                                .where(
                                  (letter) => letter == _targetLetters[index],
                                )
                                .length >
                            _targetLetters
                                    .take(index + 1)
                                    .where(
                                      (letter) =>
                                          letter == _targetLetters[index],
                                    )
                                    .length -
                                1
                      : index < _currentIndex;
                  final isCurrent =
                      (_gameMode == 'nameOrder' ||
                          _gameMode == 'bombSurvival') &&
                      index == _currentIndex;

                  Color itemBorderColor;
                  Color bgColor;
                  Color letterColor;

                  if (isCollected) {
                    itemBorderColor = ArcadeColors.accentEmerald;
                    bgColor = ArcadeColors.accentEmerald.withAlpha(50);
                    letterColor = ArcadeColors.accentEmerald;
                  } else if (isCurrent) {
                    itemBorderColor = ArcadeColors.accentCyan;
                    bgColor = ArcadeColors.accentCyan.withAlpha(40);
                    letterColor = textPrimary;
                  } else {
                    itemBorderColor = borderColor;
                    bgColor = isDark
                        ? const Color(0xFF131B2E)
                        : const Color(0xFFF1F5F9);
                    letterColor = isDark ? Colors.white38 : Colors.black38;
                  }

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: itemBorderColor,
                        width: isCurrent ? 2.0 : 1.2,
                      ),
                    ),
                    child: Center(
                      child: isCollected
                          ? const Icon(
                              Icons.check_rounded,
                              color: ArcadeColors.accentEmerald,
                              size: 18,
                            )
                          : Text(
                              letter,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: letterColor,
                              ),
                            ),
                    ),
                  );
                }),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: ArcadeColors.accentCyan.withAlpha(30),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ArcadeColors.accentCyan, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'TARGET: ',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: textPrimary.withAlpha(200),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: ArcadeColors.accentCyan,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _currentTargetLetter,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '• SHOOT MATCHING LETTER!',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: ArcadeColors.accentCyan,
                    ),
                  ),
                ],
              ),
            ),

          if (_gameMode == 'bombSurvival') ...[
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 4,
              children: [
                _buildLegendChip(
                  icon: Icons.star_rounded,
                  label: '+25',
                  color: ArcadeColors.accentAmber,
                ),
                _buildLegendChip(
                  icon: Icons.shield_rounded,
                  label: '+1 LIFE',
                  color: ArcadeColors.accentEmerald,
                ),
                _buildLegendChip(
                  icon: Icons.dangerous_rounded,
                  label: 'BOMB -1 LIFE',
                  color: ArcadeColors.neonRed,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLegendChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(140)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGunWeapon() {
    return Positioned(
      bottom: -15,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _recoilAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, -_recoilAnimation.value),
              child: Transform.rotate(angle: _gunAimAngle, child: child),
            );
          },
          child: Center(
            child: SizedBox(
              width: 220,
              height: 180,
              child: Lottie.asset(
                'assets/images/akm_gun.json',
                fit: BoxFit.contain,
                repeat: false,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark
        ? const Color(0xFF0B0F19)
        : const Color(0xFFF1F5F9);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Background Game Arena
            if (_game != null) Positioned.fill(child: GameWidget(game: _game!)),

            // Top HUD (Theme-aware)
            Positioned(top: 0, left: 0, right: 0, child: _buildTopHUD(isDark)),

            // Endless Round Transition Banner
            if (_roundBannerText != null)
              Positioned(
                top: 150,
                left: 24,
                right: 24,
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A).withAlpha(230),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: ArcadeColors.accentCyan,
                          width: 1.8,
                        ),
                      ),
                      child: Text(
                        _roundBannerText!,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                          color: ArcadeColors.accentCyan,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Bottom AKM Gun
            _buildGunWeapon(),
          ],
        ),
      ),
    );
  }
}
