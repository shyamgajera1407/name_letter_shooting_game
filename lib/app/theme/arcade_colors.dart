import 'package:flutter/material.dart';

/// Modern game color palette constants for Name Shooter.
/// Features contemporary game styling, sleek gradients, and refined contrasts.
class ArcadeColors {
  ArcadeColors._();

  // Modern Dark Palette (Slate / Obsidian)
  static const Color darkBackground = Color(0xFF0F172A); // Slate 900
  static const Color darkSurface = Color(0xFF1E293B); // Slate 800
  static const Color darkCard = Color(0xFF1E293B);
  static const Color darkBorder = Color(0xFF334155); // Slate 700
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  // Modern Light Palette
  static const Color lightBackground = Color(0xFFF8FAFC); // Slate 50
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0); // Slate 200
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);

  // Contemporary Game Accents
  static const Color primaryGradientStart = Color(0xFF4F46E5); // Indigo 600
  static const Color primaryGradientEnd = Color(0xFF06B6D4); // Cyan 500
  static const Color accentIndigo = Color(0xFF6366F1); // Indigo 500
  static const Color accentCyan = Color(0xFF0EA5E9); // Sky 500
  static const Color accentPurple = Color(0xFFA855F7); // Purple 500
  static const Color accentRose = Color(0xFFF43F5E); // Rose 500
  static const Color accentEmerald = Color(0xFF10B981); // Emerald 500
  static const Color accentAmber = Color(0xFFF59E0B); // Amber 500

  // Fallback compatibility aliases
  static const Color neonCyan = accentCyan;
  static const Color neonCyanDark = Color(0xFF0284C7);
  static const Color neonMagenta = accentRose;
  static const Color neonGreen = accentEmerald;
  static const Color neonAmber = accentAmber;
  static const Color neonRed = Color(0xFFEF4444);
  static const Color neonPurple = accentPurple;
}
