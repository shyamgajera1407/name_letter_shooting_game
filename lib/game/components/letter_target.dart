import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../app/theme/arcade_colors.dart';
import '../../domain/game_rules.dart';
import '../name_shooter_game.dart';

/// Floating neon target in the arcade arena (A–Z letter, Gold Bonus, or Red Bomb).
/// Features comfortable touch sizing (+32dp hit target) and smooth gliding.
class LetterTarget extends PositionComponent
    with HasGameReference<NameShooterGame> {
  final String character;
  final bool isTarget;
  final TargetKind kind;
  final Color neonColor;
  final bool isDark;
  final double? maxLifetime;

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
    this.kind = TargetKind.letter,
    this.maxLifetime,
    Color? color,
    this.radius = 32.0, // Comfortable mobile touch target
    this.isDark = true,
  }) : neonColor =
           color ??
           switch (kind) {
             TargetKind.goldStar => ArcadeColors.accentAmber,
             TargetKind.goldShield => ArcadeColors.accentAmber,
             TargetKind.redBomb => ArcadeColors.neonRed,
             TargetKind.letter =>
               isTarget ? ArcadeColors.accentCyan : ArcadeColors.accentPurple,
           },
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
    if (maxLifetime != null && _timeAlive >= maxLifetime!) {
      isDestroyed = true;
      game.onTargetExpired(this);
      removeFromParent();
      return;
    }

    final pulseFreq = kind == TargetKind.redBomb ? 5.5 : 3.0;
    final pulseAmp = kind == TargetKind.redBomb ? 0.06 : 0.03;
    _scale = 1.0 + pulseAmp * sin(_timeAlive * pulseFreq);

    // Update position with continuous boundary bounce physics
    position += velocity * dt;

    final gameWidth = game.size.x;
    final gameHeight = game.size.y;

    // Boundary bounce constraints (keeping space for top HUD and bottom gun)
    final minX = radius + 14;
    final maxX = max(minX, gameWidth - radius - 14);
    final minY = radius + 100;
    final maxY = max(minY, gameHeight - radius - 180);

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

  double get _fadeOpacity {
    if (maxLifetime == null) return 1.0;
    final remaining = maxLifetime! - _timeAlive;
    if (remaining >= 0.45) return 1.0;
    return (remaining / 0.45).clamp(0.0, 1.0);
  }

  @override
  void render(Canvas canvas) {
    if (isDestroyed) return;

    final opacity = _fadeOpacity;
    if (opacity <= 0) return;

    canvas.save();
    canvas.scale(_scale, _scale);

    // Outer Neon Glow
    final glowPaint = Paint()
      ..color = neonColor.withAlpha(((isDark ? 95 : 65) * opacity).toInt())
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(Offset.zero, radius + 4, glowPaint);

    // Inner Card Fill
    final fillColor = switch (kind) {
      TargetKind.goldStar || TargetKind.goldShield =>
        isDark ? const Color(0xFF1F1608) : const Color(0xFFFFFBEB),
      TargetKind.redBomb =>
        isDark ? const Color(0xFF260B12) : const Color(0xFFFEF2F2),
      TargetKind.letter => isDark ? const Color(0xFF0F172A) : Colors.white,
    };
    final fillPaint = Paint()
      ..color = fillColor.withAlpha((255 * opacity).toInt())
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset.zero, radius, fillPaint);

    // Neon Border Ring
    final borderPaint = Paint()
      ..color = neonColor.withAlpha((255 * opacity).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = kind == TargetKind.letter ? 2.5 : 3.0;
    canvas.drawCircle(Offset.zero, radius, borderPaint);

    switch (kind) {
      case TargetKind.letter:
        _renderLetterGlyph(canvas, opacity);
      case TargetKind.goldStar:
        _renderGoldStar(canvas, opacity);
      case TargetKind.goldShield:
        _renderGoldShield(canvas, opacity);
      case TargetKind.redBomb:
        _renderRedBomb(canvas, opacity);
    }

    canvas.restore();
  }

  void _renderLetterGlyph(Canvas canvas, double opacity) {
    final textColor = (isDark ? Colors.white : const Color(0xFF0F172A))
        .withAlpha((255 * opacity).toInt());
    final textPainter = TextPainter(
      text: TextSpan(
        text: character,
        style: TextStyle(
          color: textColor,
          fontSize: radius * 1.05,
          fontWeight: FontWeight.w900,
          shadows: [
            Shadow(
              color: neonColor.withAlpha(
                ((isDark ? 200 : 120) * opacity).toInt(),
              ),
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
  }

  void _renderGoldStar(Canvas canvas, double opacity) {
    final alpha = (255 * opacity).toInt();
    final starPath = Path();
    const points = 5;
    final outerR = radius * 0.44;
    final innerR = radius * 0.20;
    final centerY = -radius * 0.14;

    for (var i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final angle = -pi / 2 + i * pi / points;
      final x = cos(angle) * r;
      final y = centerY + sin(angle) * r;
      if (i == 0) {
        starPath.moveTo(x, y);
      } else {
        starPath.lineTo(x, y);
      }
    }
    starPath.close();

    canvas.drawPath(
      starPath,
      Paint()
        ..color = ArcadeColors.accentAmber.withAlpha(alpha)
        ..style = PaintingStyle.fill,
    );

    _paintSubLabel(
      canvas,
      '+25',
      Offset(0, radius * 0.46),
      (isDark ? Colors.amber.shade200 : const Color(0xFF92400E)).withAlpha(
        alpha,
      ),
    );
  }

  void _renderGoldShield(Canvas canvas, double opacity) {
    final alpha = (255 * opacity).toInt();
    final cy = -radius * 0.12;
    final shieldPath = Path()
      ..moveTo(0, cy - radius * 0.42)
      ..lineTo(radius * 0.36, cy - radius * 0.25)
      ..lineTo(radius * 0.32, cy + radius * 0.12)
      ..quadraticBezierTo(0, cy + radius * 0.46, 0, cy + radius * 0.46)
      ..quadraticBezierTo(
        -radius * 0.32,
        cy + radius * 0.12,
        -radius * 0.36,
        cy - radius * 0.25,
      )
      ..close();

    canvas.drawPath(
      shieldPath,
      Paint()
        ..color = ArcadeColors.accentEmerald.withAlpha(alpha)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      shieldPath,
      Paint()
        ..color = ArcadeColors.accentAmber.withAlpha(alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Cross / + inside shield
    final crossPaint = Paint()
      ..color = Colors.white.withAlpha(alpha)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(-5, cy), Offset(5, cy), crossPaint);
    canvas.drawLine(Offset(0, cy - 5), Offset(0, cy + 5), crossPaint);

    _paintSubLabel(
      canvas,
      '+1 LIFE',
      Offset(0, radius * 0.48),
      (isDark ? ArcadeColors.accentEmerald : const Color(0xFF065F46)).withAlpha(
        alpha,
      ),
      fontSize: 9.5,
    );
  }

  void _renderRedBomb(Canvas canvas, double opacity) {
    final alpha = (255 * opacity).toInt();
    final bombCenter = Offset(-1, 3);
    final bombRadius = radius * 0.36;

    // Bomb sphere
    canvas.drawCircle(
      bombCenter,
      bombRadius,
      Paint()
        ..color = (isDark ? const Color(0xFF1E293B) : const Color(0xFF334155))
            .withAlpha(alpha),
    );
    canvas.drawCircle(
      bombCenter,
      bombRadius,
      Paint()
        ..color = ArcadeColors.neonRed.withAlpha(alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Highlight on bomb
    canvas.drawCircle(
      Offset(bombCenter.dx - 4, bombCenter.dy - 4),
      2.5,
      Paint()..color = Colors.white.withAlpha((180 * opacity).toInt()),
    );

    // Fuse cap & curved fuse
    final fuseStart = Offset(bombCenter.dx + 4, bombCenter.dy - bombRadius + 1);
    final fuseEnd = Offset(bombCenter.dx + 12, bombCenter.dy - bombRadius - 9);
    canvas.drawLine(
      fuseStart,
      fuseEnd,
      Paint()
        ..color = ArcadeColors.accentAmber.withAlpha(alpha)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );

    // Lit spark
    canvas.drawCircle(
      fuseEnd,
      3.5,
      Paint()..color = ArcadeColors.accentAmber.withAlpha(alpha),
    );

    // Danger label so hazard is clear beyond color
    _paintSubLabel(
      canvas,
      'BOMB',
      Offset(0, radius * 0.56),
      ArcadeColors.neonRed.withAlpha(alpha),
      fontSize: 8.5,
    );
  }

  void _paintSubLabel(
    Canvas canvas,
    String label,
    Offset centerOffset,
    Color color, {
    double fontSize = 11.0,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(
      canvas,
      Offset(
        centerOffset.dx - painter.width / 2,
        centerOffset.dy - painter.height / 2,
      ),
    );
  }

  /// Checks if a shot tap coordinate hits this target letter.
  /// Uses a generous touch radius (+24dp) for seamless and easy mobile arcade shooting.
  bool containsTap(Vector2 tapPosition) {
    if (isDestroyed) return false;
    return (tapPosition - position).length <= (radius * _scale + 24.0);
  }
}
