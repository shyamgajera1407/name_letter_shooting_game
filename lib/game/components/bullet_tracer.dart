import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Plasma bullet tracer projectile beam from weapon barrel to impact position.
/// Renders bright Golden/Orange on hit and blazing Crimson Red on miss.
class BulletTracerComponent extends Component {
  final Vector2 from;
  final Vector2 to;
  final bool isMiss;

  double _lifeTime = 0.0;
  static const double duration = 0.18;

  BulletTracerComponent({
    required this.from,
    required this.to,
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
    final fade = 1.0 - progress;
    final alpha = (fade * 255).toInt();

    if (alpha <= 0) return;

    // Fast-traveling projectile head along trajectory
    final travelFraction = (progress * 2.2).clamp(0.0, 1.0);
    final headOffset = Offset(
      from.x + (to.x - from.x) * travelFraction,
      from.y + (to.y - from.y) * travelFraction,
    );

    // Dynamic Colors based on Hit vs Miss
    final Color outerGlowColor = isMiss
        ? const Color(0xFFFF1744) // Bright Crimson Red for Miss
        : const Color(0xFFFF6D00); // Fiery Neon Orange for Hit

    final Color midPlasmaColor = isMiss
        ? const Color(0xFFFF5252) // Vibrant Red
        : const Color(0xFFFFD600); // Golden Yellow

    // 1. Blazing Outer Glow Beam
    final outerGlowPaint = Paint()
      ..color = outerGlowColor.withAlpha((alpha * 0.75).toInt())
      ..strokeWidth = 10.0 * fade
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawLine(from.toOffset(), headOffset, outerGlowPaint);

    // 2. Mid Energy Plasma Beam
    final plasmaPaint = Paint()
      ..color = midPlasmaColor.withAlpha((alpha * 0.95).toInt())
      ..strokeWidth = 5.0 * fade
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(from.toOffset(), headOffset, plasmaPaint);

    // 3. Core Incandescent White Beam
    final corePaint = Paint()
      ..color = Colors.white.withAlpha(alpha)
      ..strokeWidth = 2.5 * fade
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(from.toOffset(), headOffset, corePaint);

    // 4. Glowing Bullet Projectile Head
    final bulletHeadGlow = Paint()
      ..color = outerGlowColor.withAlpha(alpha)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(headOffset, 6.0 * fade + 2.0, bulletHeadGlow);

    final bulletHeadCore = Paint()..color = Colors.white.withAlpha(alpha);
    canvas.drawCircle(headOffset, 3.5 * fade + 1.0, bulletHeadCore);

    // 5. Impact Shockwave Burst & Crosshair Spikes at destination
    if (travelFraction >= 0.7) {
      final impactProgress = ((progress - 0.3) / 0.7).clamp(0.0, 1.0);
      final impactAlpha = ((1.0 - impactProgress) * 255).toInt();

      if (impactAlpha > 0) {
        // Shockwave Ring
        final ringRadius = 24.0 * impactProgress + 4.0;
        final ringPaint = Paint()
          ..color = midPlasmaColor.withAlpha(impactAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 * (1.0 - impactProgress);
        canvas.drawCircle(to.toOffset(), ringRadius, ringPaint);

        // Core Impact Flash
        final flashPaint = Paint()
          ..color = Colors.white.withAlpha((impactAlpha * 0.8).toInt())
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
        canvas.drawCircle(
          to.toOffset(),
          10.0 * (1.0 - impactProgress),
          flashPaint,
        );

        // 4 Spikes of Aim Light
        final spikePaint = Paint()
          ..color = outerGlowColor.withAlpha(impactAlpha)
          ..strokeWidth = 2.0 * (1.0 - impactProgress);
        final spikeLen = 16.0 * impactProgress + 6.0;

        canvas.drawLine(
          to.toOffset() + Offset(-spikeLen, 0),
          to.toOffset() + Offset(spikeLen, 0),
          spikePaint,
        );
        canvas.drawLine(
          to.toOffset() + Offset(0, -spikeLen),
          to.toOffset() + Offset(0, spikeLen),
          spikePaint,
        );
      }
    }
  }
}
