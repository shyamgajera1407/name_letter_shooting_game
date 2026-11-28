import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Clear reticle showing the current drag-to-aim position.
class CrosshairComponent extends PositionComponent {
  CrosshairComponent({required Vector2 position})
    : super(position: position, size: Vector2.all(36), anchor: Anchor.center);

  @override
  void render(Canvas canvas) {
    final paint = Paint()
      ..color = const Color(0xFF00F5FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(Offset.zero, 13, paint);
    canvas.drawLine(const Offset(-18, 0), const Offset(-7, 0), paint);
    canvas.drawLine(const Offset(7, 0), const Offset(18, 0), paint);
    canvas.drawLine(const Offset(0, -18), const Offset(0, -7), paint);
    canvas.drawLine(const Offset(0, 7), const Offset(0, 18), paint);
  }
}
