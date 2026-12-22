import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Fine interlaced line-work, like the engraving on printed money. Decorative.
class EngravedPattern extends CustomPainter {
  const EngravedPattern({required this.color, this.petals = 7});

  final Color color;

  /// Changes the rosette, so each calculator has its own.
  final int petals;

  static const _rings = 14;
  static const _steps = 180;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..isAntiAlias = true;
    final center = Offset(size.width - 12, size.height - 8);
    final outer = math.min(size.width * 0.62, 150.0);

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var ring = 0; ring < _rings; ring++) {
      final radius = outer * (0.28 + 0.72 * ring / (_rings - 1));
      final phase = ring * math.pi / _rings;
      final path = Path();
      for (var step = 0; step <= _steps; step++) {
        final angle = 2 * math.pi * step / _steps;
        final r = radius * (1 + 0.16 * math.sin(petals * angle + phase));
        final point = center + Offset(math.cos(angle), math.sin(angle)) * r;
        step == 0
            ? path.moveTo(point.dx, point.dy)
            : path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path..close(), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(EngravedPattern oldDelegate) =>
      oldDelegate.color != color || oldDelegate.petals != petals;
}
