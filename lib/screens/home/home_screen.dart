import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';

import '../../app/app_routes.dart';
import '../../app/theme/arcade_colors.dart';
import '../../data/models/game_settings.dart';
import '../../data/models/player_profile.dart';
import '../../data/repositories/history_repository.dart';
import '../../data/repositories/player_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../services/audio_service.dart';
import '../../services/theme_service.dart';

/// Modern arcade home dashboard screen.
/// Features cohesive card spacing, polished mode selection without clutter,
/// and responsive mobile layout for both Light and Dark themes.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _playerRepository = HivePlayerRepository();
  final _historyRepository = HiveHistoryRepository();
  final _settingsRepository = HiveSettingsRepository();

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  PlayerProfile? _profile;
  GameSettings _settings = const GameSettings();
  int _bestScore = 0;
  int _totalGames = 0;
  bool _isLoading = true;

  // Selected mode: ordered name letters or any remaining name letter.
  String _selectedMode = 'nameOrder';

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.985, end: 1.015).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _loadDashboardData();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    final profile = await _playerRepository.getProfile();
    final bestScore = await _historyRepository.getBestScore();
    final totalGames = await _historyRepository.getTotalGames();
    final settings = await _settingsRepository.getSettings();

    if (mounted) {
      setState(() {
        _profile = profile;
        _bestScore = bestScore;
        _totalGames = totalGames;
        _settings = settings;
        _selectedMode =
            (settings.gameMode == 'challenge' ||
                settings.gameMode == 'random15')
            ? 'random15'
            : 'nameOrder';
        _isLoading = false;
      });
    }
  }

  Future<void> _updateSettings(GameSettings newSettings) async {
    setState(() {
      _settings = newSettings;
    });
    AudioService.updateSoundEnabled(newSettings.soundEnabled);
    await _settingsRepository.saveSettings(newSettings);
  }

  Future<void> _selectGameMode(String mode) async {
    setState(() => _selectedMode = mode);
    final updated = _settings.copyWith(gameMode: mode);
    await _settingsRepository.saveSettings(updated);
    if (mounted) setState(() => _settings = updated);
  }

  Future<void> _confirmAndLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF131B2E)
              : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Log Out',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          content: Text(
            'Are you sure you want to log out? You will return to the registration screen.',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF94A3B8)
                  : const Color(0xFF64748B),
            ),
          ),
          actions: [
            TextButton(
              key: const Key('dialog_cancel_button'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white70
                      : Colors.black87,
                ),
              ),
            ),
            ElevatedButton(
              key: const Key('dialog_logout_button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: ArcadeColors.accentRose,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: Text(
                'Log Out',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await _playerRepository.deleteProfile();
      if (mounted) {
        Navigator.of(context)
            .pushNamedAndRemoveUntil(AppRoutes.registration, (route) => false);
      }
    }
  }

  Widget _buildRightDrawer(bool isDark) {
    final drawerBg = isDark ? const Color(0xFF0F1728) : Colors.white;
    final textPrimary = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF0F172A);
    final textSecondary = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);
    final borderColor = isDark
        ? const Color(0xFF263352)
        : const Color(0xFFE2E8F0);

    return Drawer(
      backgroundColor: drawerBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(left: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'PROFILE & SETTINGS',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: ArcadeColors.accentCyan,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 22),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            Expanded(
              child: ListView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                children: [
                  // Profile Identity Header
                  Center(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                ArcadeColors.primaryGradientStart,
                                ArcadeColors.primaryGradientEnd,
                              ],
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 36,
                            backgroundColor: isDark
                                ? const Color(0xFF0B0F19)
                                : const Color(0xFFF1F5F9),
                            child: Text(
                              (_profile?.displayName.isNotEmpty == true)
                                  ? _profile!.displayName[0].toUpperCase()
                                  : 'P',
                              style: GoogleFonts.poppins(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: ArcadeColors.accentCyan,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _profile?.displayName ?? 'Player',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          'Ready to Play',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Mini Stats Cards
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF131B2E)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text(
                              '$_bestScore',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: ArcadeColors.accentAmber,
                              ),
                            ),
                            Text(
                              'Best Score',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                        Container(width: 1, height: 26, color: borderColor),
                        Column(
                          children: [
                            Text(
                              '$_totalGames',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: ArcadeColors.accentCyan,
                              ),
                            ),
                            Text(
                              'Missions',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Settings Section Title
                  Text(
                    'PREFERENCES',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Dark / Light Theme Toggle Tile
                  ValueListenableBuilder<ThemeMode>(
                    valueListenable: ThemeService.themeModeNotifier,
                    builder: (context, mode, _) {
                      final isCurrentlyDark = mode == ThemeMode.dark;
                      return SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        secondary: Icon(
                          isCurrentlyDark
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          color: isCurrentlyDark
                              ? ArcadeColors.neonAmber
                              : ArcadeColors.neonPurple,
                        ),
                        title: Text(
                          isCurrentlyDark ? 'Dark Theme' : 'Light Theme',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        value: isCurrentlyDark,
                        onChanged: (_) => ThemeService.toggleTheme(),
                      );
                    },
                  ),

                  // Sound FX Toggle Tile
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    secondary: Icon(
                      _settings.soundEnabled
                          ? Icons.volume_up_rounded
                          : Icons.volume_off_rounded,
                      color: ArcadeColors.accentCyan,
                    ),
                    title: Text(
                      'Sound Effects',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                    value: _settings.soundEnabled,
                    onChanged: (val) =>
                        _updateSettings(_settings.copyWith(soundEnabled: val)),
                  ),

                  // Music Toggle Tile
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    secondary: Icon(
                      _settings.musicEnabled
                          ? Icons.music_note_rounded
                          : Icons.music_off_rounded,
                      color: ArcadeColors.accentPurple,
                    ),
                    title: Text(
                      'Background Music',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                    value: _settings.musicEnabled,
                    onChanged: (val) =>
                        _updateSettings(_settings.copyWith(musicEnabled: val)),
                  ),

                  // Vibration Toggle Tile
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    secondary: Icon(
                      _settings.vibrationEnabled
                          ? Icons.vibration_rounded
                          : Icons.smartphone_rounded,
                      color: ArcadeColors.accentEmerald,
                    ),
                    title: Text(
                      'Haptic Feedback',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                    value: _settings.vibrationEnabled,
                    onChanged: (val) => _updateSettings(
                      _settings.copyWith(vibrationEnabled: val),
                    ),
                  ),

                  const SizedBox(height: 8),
                  Text(
                    'DIFFICULTY',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _settings.difficulty,
                    isExpanded: true,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: isDark
                          ? const Color(0xFF131B2E)
                          : const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'easy',
                        child: Text(
                          'Easy · 5 lives',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'normal',
                        child: Text(
                          'Normal · 3 lives',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'hard',
                        child: Text(
                          'Hard · 2 lives',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        _updateSettings(_settings.copyWith(difficulty: value));
                      }
                    },
                  ),
                ],
              ),
            ),

            // Drawer Bottom: Log Out Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  key: const Key('drawer_logout_button'),
                  onPressed: _confirmAndLogout,
                  icon: const Icon(
                    Icons.logout_rounded,
                    color: ArcadeColors.accentRose,
                    size: 18,
                  ),
                  label: Text(
                    'Log Out',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: ArcadeColors.accentRose,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: ArcadeColors.accentRose,
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopAppBar(Color textPrimary, bool isDark) {
    return GestureDetector(
      key: const Key('home_top_app_bar'),
      behavior: HitTestBehavior.opaque,
      onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF131B2E).withAlpha(180)
              : Colors.white.withAlpha(200),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? const Color(0xFF263352) : const Color(0xFFE2E8F0),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(isDark ? 30 : 8),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        ArcadeColors.primaryGradientStart,
                        ArcadeColors.primaryGradientEnd,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.gps_fixed_rounded,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NAME SHOOTER',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.8,
                        color: textPrimary,
                      ),
                    ),
                    Text(
                      'Tap for Profile & Settings',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: ArcadeColors.accentCyan,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Profile Avatar opens Right Slider Drawer
            Container(
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [
                    ArcadeColors.primaryGradientStart,
                    ArcadeColors.primaryGradientEnd,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: ArcadeColors.primaryGradientStart.withAlpha(
                      isDark ? 90 : 45,
                    ),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: isDark
                    ? const Color(0xFF0F172A)
                    : const Color(0xFFF1F5F9),
                child: Text(
                  (_profile?.displayName.isNotEmpty == true)
                      ? _profile!.displayName[0].toUpperCase()
                      : 'P',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: ArcadeColors.accentCyan,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroPlayCard(BuildContext context, bool isDark) {
    return ScaleTransition(
      scale: _pulseAnimation,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              ArcadeColors.primaryGradientStart,
              Color(0xFF2563EB),
              ArcadeColors.primaryGradientEnd,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: ArcadeColors.primaryGradientStart.withAlpha(
                isDark ? 100 : 50,
              ),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Clean Greeting Header (No circular play icon as requested)
            Text(
              'READY TO PLAY',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.0,
                color: Colors.white.withAlpha(220),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _profile?.displayName ?? 'Player',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 18),

            // Two Mode Option Tabs
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(45),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _selectGameMode('nameOrder'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _selectedMode == 'nameOrder'
                              ? Colors.white
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: _selectedMode == 'nameOrder'
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withAlpha(40),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.format_list_numbered_rounded,
                                  size: 16,
                                  color: _selectedMode == 'nameOrder'
                                      ? ArcadeColors.primaryGradientStart
                                      : Colors.white70,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Name Order',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _selectedMode == 'nameOrder'
                                        ? ArcadeColors.primaryGradientStart
                                        : Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Name Letters • 3 Lives',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: _selectedMode == 'nameOrder'
                                    ? const Color(0xFF64748B)
                                    : Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _selectGameMode('random15'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _selectedMode == 'random15'
                              ? Colors.white
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: _selectedMode == 'random15'
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withAlpha(40),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.gps_fixed_rounded,
                                  size: 16,
                                  color: _selectedMode == 'random15'
                                      ? ArcadeColors.accentPurple
                                      : Colors.white70,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '15 Shots',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _selectedMode == 'random15'
                                        ? ArcadeColors.accentPurple
                                        : Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Free Target • 15 Ammo',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: _selectedMode == 'random15'
                                    ? const Color(0xFF64748B)
                                    : Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Big Action Button
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () =>
                    Navigator.of(context)
                        .pushNamed(AppRoutes.game, arguments: _selectedMode),
                icon: const Icon(Icons.sports_esports_rounded, size: 22),
                label: Text(
                  'PLAY NOW',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: ArcadeColors.primaryGradientStart,
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards(
    bool isDark,
    Color cardColor,
    Color textPrimary,
    Color textSecondary,
    Color borderColor,
  ) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(isDark ? 30 : 8),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: ArcadeColors.accentAmber.withAlpha(isDark ? 40 : 25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    color: ArcadeColors.accentAmber,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$_bestScore',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                    ),
                    Text(
                      'Best Score',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(isDark ? 30 : 8),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: ArcadeColors.accentCyan.withAlpha(isDark ? 40 : 25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.military_tech_rounded,
                    color: ArcadeColors.accentCyan,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$_totalGames',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                    ),
                    Text(
                      'Missions',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomAnimatedShowcase(bool isDark) {
    return Expanded(
      child: Center(
        child: SizedBox(
          width: 220,
          height: 160,
          child: Lottie.asset(
            'assets/images/akm_gun.json',
            fit: BoxFit.contain,
            repeat: true,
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
        : const Color(0xFFF6F8FC);
    final cardColor = isDark ? const Color(0xFF131B2E) : Colors.white;
    final textPrimary = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF0F172A);
    final textSecondary = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);
    final borderColor = isDark
        ? const Color(0xFF263352)
        : const Color(0xFFE2E8F0);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: backgroundColor,
      endDrawer: _buildRightDrawer(isDark),
      body: Stack(
        children: [
          // Ambient Glow Accents
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ArcadeColors.primaryGradientStart.withAlpha(
                  isDark ? 40 : 20,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -60,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ArcadeColors.primaryGradientEnd.withAlpha(
                  isDark ? 30 : 15,
                ),
              ),
            ),
          ),

          SafeArea(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Top Section: Full-touch App Bar
                        _buildTopAppBar(textPrimary, isDark),
                        const SizedBox(height: 18),

                        // Hero Play Mission Animated Card (Polished, no clutter play icon)
                        _buildHeroPlayCard(context, isDark),
                        const SizedBox(height: 18),

                        // Stats Cards
                        _buildStatsCards(
                          isDark,
                          cardColor,
                          textPrimary,
                          textSecondary,
                          borderColor,
                        ),
                        const SizedBox(height: 12),

                        // Bottom Showcase Animation replacing history & settings buttons
                        _buildBottomAnimatedShowcase(isDark),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
