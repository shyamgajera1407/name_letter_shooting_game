import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Fiery glowing muzzle flash at the weapon tip when firing.
/// Glows golden amber on hit and crimson red on miss.
class MuzzleFlashComponent extends Component {
  final Vector2 position;
  final double angle;
  final bool isMiss;

  double _lifeTime = 0.0;
  static const double duration = 0.10;

  MuzzleFlashComponent({
    required this.position,
    this.angle = 0.0,
    this.isMiss = false,
  });

  @override
  void update(double dt) {
    super.update(dt);
    _lifeTime += dt;
    if (_lifeTime >= duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final progress = (_lifeTime / duration).clamp(0.0, 1.0);
    final alpha = ((1.0 - progress) * 255).toInt();
    if (alpha <= 0) return;

    canvas.save();
    canvas.translate(position.x, position.y);
    canvas.rotate(angle);

    final flashRadius = 24.0 * (1.0 - progress * 0.4);

    final Color glowColor = isMiss
        ? const Color(0xFFFF1744)
        : const Color(0xFFFF6D00);
    final Color coreColor = isMiss
        ? const Color(0xFFFF5252)
        : const Color(0xFFFFD600);

    // Glowing Starburst / Flash
    final glowPaint = Paint()
      ..color = glowColor.withAlpha(alpha ~/ 2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(Offset.zero, flashRadius * 1.6, glowPaint);

    final plasmaPaint = Paint()..color = coreColor.withAlpha(alpha);
    canvas.drawCircle(Offset.zero, flashRadius * 0.9, plasmaPaint);

    final centerPaint = Paint()..color = Colors.white.withAlpha(alpha);
    canvas.drawCircle(Offset.zero, flashRadius * 0.5, centerPaint);

    // Spikes of light
    final spikePaint = Paint()
      ..color = glowColor.withAlpha(alpha)
      ..strokeWidth = 2.5 * (1.0 - progress);

    for (int i = 0; i < 4; i++) {
      final a = i * (pi / 2) + (_lifeTime * 6);
      final dx = cos(a) * flashRadius * 2.2;
      final dy = sin(a) * flashRadius * 2.2;
      canvas.drawLine(Offset.zero, Offset(dx, dy), spikePaint);
    }

    canvas.restore();
  }
}
