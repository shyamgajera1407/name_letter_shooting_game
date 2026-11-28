import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../app/theme/arcade_colors.dart';

/// Floating popup text indicating score gain or warning feedback.
class FloatingScoreComponent extends PositionComponent {
  final String text;
  final Color textColor;
  double _lifeTime = 0.0;
  static const double duration = 0.7;

  FloatingScoreComponent({
    required this.text,
    required Vector2 position,
    this.textColor = ArcadeColors.accentCyan,
  }) : super(position: position.clone(), anchor: Anchor.center);

  @override
  void update(double dt) {
    super.update(dt);
    _lifeTime += dt;
    // Float upward
    position.y -= 45 * dt;

    if (_lifeTime >= duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final progress = (_lifeTime / duration).clamp(0.0, 1.0);
    final alpha = ((1.0 - progress) * 255).toInt();
    if (alpha <= 0) return;

    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: textColor.withAlpha(alpha),
          fontSize: 16,
          fontWeight: FontWeight.w900,
          fontFamily: 'Poppins',
          shadows: [
            Shadow(
              color: Colors.black.withAlpha(alpha ~/ 2),
              blurRadius: 4,
              offset: const Offset(0, 2),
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
}
