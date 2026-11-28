import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../app/theme/arcade_colors.dart';

class _Particle {
  Vector2 pos;
  Vector2 vel;
  double radius;
  Color color;

  _Particle({
    required this.pos,
    required this.vel,
    required this.radius,
    required this.color,
  });
}

/// Shatter burst explosion particles when a target letter is destroyed.
class HitParticlesComponent extends Component {
  final Vector2 center;
  final Color baseColor;
  final List<_Particle> _particles = [];

  double _lifeTime = 0.0;
  static const double duration = 0.45;

  HitParticlesComponent({
    required this.center,
    this.baseColor = ArcadeColors.accentCyan,
    int particleCount = 18,
  }) {
    final rand = Random();
    final colors = [
      baseColor,
      Colors.white,
      ArcadeColors.accentAmber,
      ArcadeColors.accentEmerald,
    ];

    for (int i = 0; i < particleCount; i++) {
      final angle = rand.nextDouble() * 2 * pi;
      final speed = 80 + rand.nextDouble() * 220;
      _particles.add(
        _Particle(
          pos: center.clone(),
          vel: Vector2(cos(angle) * speed, sin(angle) * speed),
          radius: 3.0 + rand.nextDouble() * 3.5,
          color: colors[rand.nextInt(colors.length)],
        ),
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _lifeTime += dt;
    if (_lifeTime >= duration) {
      removeFromParent();
      return;
    }

    for (final p in _particles) {
      p.pos += p.vel * dt;
      p.vel *= 0.94; // Air drag deceleration
    }
  }

  @override
  void render(Canvas canvas) {
    final progress = (_lifeTime / duration).clamp(0.0, 1.0);
    final alpha = ((1.0 - progress) * 255).toInt();
    if (alpha <= 0) return;

    for (final p in _particles) {
      final paint = Paint()
        ..color = p.color.withAlpha(alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(
        p.pos.toOffset(),
        p.radius * (1.0 - progress * 0.4),
        paint,
      );
    }
  }
}
