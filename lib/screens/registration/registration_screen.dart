import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/app_routes.dart';
import '../../app/theme/arcade_colors.dart';
import '../../data/models/player_profile.dart';
import '../../data/repositories/player_repository.dart';
import '../../domain/name_normalizer.dart';

/// Modern player registration screen.
/// Prompts for the display name that forms the game's target letter sequence.
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _playerRepository = HivePlayerRepository();

  bool _isSubmitting = false;
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (_inlineError != null) {
      setState(() {
        _inlineError = null;
      });
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _nameController.removeListener(_onTextChanged);
    _nameController.dispose();
    super.dispose();
  }

  String get _normalizedTarget =>
      NameNormalizer.extractTargetLetters(_nameController.text);

  bool get _isInputReady => NameNormalizer.isValid(_nameController.text);

  Future<void> _handleStartGame() async {
    final validationError = NameNormalizer.validate(_nameController.text);
    if (validationError != null) {
      setState(() {
        _inlineError = validationError;
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _inlineError = null;
    });

    try {
      final cleanName = NameNormalizer.cleanDisplayName(_nameController.text);
      final profile = PlayerProfile(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        displayName: cleanName,
        normalizedName: _normalizedTarget,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _playerRepository.saveProfile(profile);

      if (mounted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error saving profile: $e',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
            ),
            backgroundColor: ArcadeColors.accentRose,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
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
    final inputFill = isDark
        ? const Color(0xFF0F1728)
        : const Color(0xFFF1F5F9);
    final inputBorder = isDark
        ? const Color(0xFF263352)
        : const Color(0xFFE2E8F0);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // Ambient Background Glow Accents
          Positioned(
            top: -60,
            left: -60,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ArcadeColors.primaryGradientStart.withAlpha(
                  isDark ? 40 : 25,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            right: -80,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ArcadeColors.primaryGradientEnd.withAlpha(
                  isDark ? 30 : 20,
                ),
              ),
            ),
          ),

          // Main Interactive Content
          SafeArea(
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Modern Glowing Emblem
                      Center(
                        child: Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                ArcadeColors.primaryGradientStart,
                                ArcadeColors.primaryGradientEnd,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: ArcadeColors.primaryGradientStart
                                    .withAlpha(isDark ? 110 : 70),
                                blurRadius: 28,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.gps_fixed_rounded,
                            size: 42,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Game Title
                      Text(
                        'NAME SHOOTER',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.5,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'YOUR USERNAME IS YOUR MISSION TARGET',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2.0,
                          color: ArcadeColors.accentCyan,
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Modern Card Container
                      Container(
                        padding: const EdgeInsets.all(26),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF263352)
                                : const Color(0xFFE2E8F0),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(isDark ? 80 : 18),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Enter Username',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Type your name to create your player profile and target letters.',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: textSecondary,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Username Input Field
                              TextFormField(
                                controller: _nameController,
                                maxLength: 30,
                                textCapitalization: TextCapitalization.words,
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: textPrimary,
                                ),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: inputFill,
                                  labelText: 'Username',
                                  hintText: 'Your name (e.g. AKS)',
                                  labelStyle: GoogleFonts.poppins(
                                    color: textSecondary,
                                    fontSize: 14,
                                  ),
                                  hintStyle: GoogleFonts.poppins(
                                    color: textSecondary.withAlpha(140),
                                    fontSize: 14,
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.person_rounded,
                                    color: ArcadeColors.accentIndigo,
                                    size: 22,
                                  ),
                                  suffixIcon: _nameController.text.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(
                                            Icons.close_rounded,
                                            size: 18,
                                          ),
                                          onPressed: () =>
                                              _nameController.clear(),
                                        )
                                      : null,
                                  counterText: '',
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 18,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: _inlineError != null
                                          ? ArcadeColors.accentRose
                                          : inputBorder,
                                      width: 1.5,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: _inlineError != null
                                          ? ArcadeColors.accentRose
                                          : ArcadeColors.accentIndigo,
                                      width: 2.0,
                                    ),
                                  ),
                                ),
                                onFieldSubmitted: (_) => _handleStartGame(),
                              ),
                              const SizedBox(height: 12),

                              // Dynamic Status / Validation Feedback
                              if (_inlineError != null)
                                Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.error_outline_rounded,
                                        size: 16,
                                        color: ArcadeColors.accentRose,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          _inlineError!,
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: ArcadeColors.accentRose,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else if (_isInputReady)
                                Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        size: 16,
                                        color: ArcadeColors.accentEmerald,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          'Ready: $_normalizedTarget',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: ArcadeColors.accentCyan,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else if (_nameController.text.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: Text(
                                    'Enter at least ${NameNormalizer.minTargetLetters} letter',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: ArcadeColors.accentAmber,
                                    ),
                                  ),
                                )
                              else
                                Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: Text(
                                    'Enter at least ${NameNormalizer.minTargetLetters} letter',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: textSecondary.withAlpha(180),
                                    ),
                                  ),
                                ),

                              const SizedBox(height: 26),

                              // Prominent Gradient Launch Button (Always Visible)
                              Container(
                                width: double.infinity,
                                height: 54,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      ArcadeColors.primaryGradientStart,
                                      ArcadeColors.primaryGradientEnd,
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: ArcadeColors.primaryGradientStart
                                          .withAlpha(isDark ? 100 : 70),
                                      blurRadius: 18,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: _isSubmitting
                                        ? null
                                        : _handleStartGame,
                                    child: Center(
                                      child: _isSubmitting
                                          ? const SizedBox(
                                              height: 22,
                                              width: 22,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.5,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                      Color
                                                    >(Colors.white),
                                              ),
                                            )
                                          : Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  'START GAME',
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                    letterSpacing: 1.2,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                const Icon(
                                                  Icons.arrow_forward_rounded,
                                                  size: 20,
                                                  color: Colors.white,
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
