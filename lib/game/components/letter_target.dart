import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../app/theme/arcade_colors.dart';
import '../name_shooter_game.dart';

/// Floating neon letter target in the arcade arena.
/// Features comfortable touch sizing (+32dp hit target) and smooth gliding.
class LetterTarget extends PositionComponent
    with HasGameReference<NameShooterGame> {
  final String character;
  final bool isTarget;
  final Color neonColor;
  final bool isDark;

  Vector2 velocity;
  final double radius;
  bool isDestroyed = false;
  double _timeAlive = 0.0;
  double _scale = 1.0;

  LetterTarget({
    required this.character,
    required this.isTarget,
    required Vector2 position,
    required this.velocity,
    Color? color,
    this.radius = 32.0, // Comfortable mobile touch target
    this.isDark = true,
  }) : neonColor =
           color ??
           (isTarget ? ArcadeColors.accentCyan : ArcadeColors.accentPurple),
       super(
         position: position,
         size: Vector2.all(radius * 2),
         anchor: Anchor.center,
       );

  @override
  void update(double dt) {
    super.update(dt);
    if (isDestroyed) return;

    _timeAlive += dt;
    _scale = 1.0 + 0.03 * sin(_timeAlive * 3.0);

    // Update position with continuous boundary bounce physics (never despawns on timer)
    position += velocity * dt;

    final gameWidth = game.size.x;
    final gameHeight = game.size.y;

    // Boundary bounce constraints (keeping space for top HUD and bottom gun)
    final minX = radius + 14;
    final maxX = gameWidth - radius - 14;
    final minY = radius + 100;
    final maxY = gameHeight - radius - 180;

    if (position.x <= minX) {
      position.x = minX;
      velocity.x = velocity.x.abs();
    } else if (position.x >= maxX) {
      position.x = maxX;
      velocity.x = -velocity.x.abs();
    }

    if (position.y <= minY) {
      position.y = minY;
      velocity.y = velocity.y.abs();
    } else if (position.y >= maxY) {
      position.y = maxY;
      velocity.y = -velocity.y.abs();
    }
  }

  @override
  void render(Canvas canvas) {
    if (isDestroyed) return;

    canvas.save();
    canvas.scale(_scale, _scale);

    // Outer Neon Glow
    final glowPaint = Paint()
      ..color = neonColor.withAlpha(isDark ? 90 : 60)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(Offset.zero, radius + 4, glowPaint);

    // Inner Card Fill (Obsidian in dark mode, White in light mode)
    final fillPaint = Paint()
      ..color = isDark ? const Color(0xFF0F172A) : Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset.zero, radius, fillPaint);

    // Neon Border Ring
    final borderPaint = Paint()
      ..color = neonColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(Offset.zero, radius, borderPaint);

    // Letter Glyph (White in dark mode, Deep Navy in light mode)
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final textPainter = TextPainter(
      text: TextSpan(
        text: character,
        style: TextStyle(
          color: textColor,
          fontSize: radius * 1.05,
          fontWeight: FontWeight.w900,
          shadows: [
            Shadow(
              color: neonColor.withAlpha(isDark ? 200 : 120),
              blurRadius: 8,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(-textPainter.width / 2, -textPainter.height / 2),
    );

    canvas.restore();
  }

  /// Checks if a shot tap coordinate hits this target letter.
  /// Uses a generous touch radius (+24dp) for seamless and easy mobile arcade shooting.
  bool containsTap(Vector2 tapPosition) {
    if (isDestroyed) return false;
    return (tapPosition - position).length <= (radius * _scale + 24.0);
  }
}
