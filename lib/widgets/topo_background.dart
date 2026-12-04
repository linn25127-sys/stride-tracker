import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Subtle dark topographic elevation contour lines for STRIDE splash & hero cards.
class TopoContourPainter extends CustomPainter {
  const TopoContourPainter({this.opacity = 0.055});

  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (var ring = 0; ring < 9; ring++) {
      final path = Path();
      final baseY = size.height * (0.08 + ring * 0.11);
      final amp = 14.0 + (ring % 3) * 7.0;
      final freq = 1.4 + (ring % 2) * 0.6;
      final phase = ring * 0.85;

      for (var i = 0; i <= 48; i++) {
        final t = i / 48.0;
        final x = t * size.width;
        final y =
            baseY +
            math.sin(t * math.pi * 2 * freq + phase) * amp +
            math.cos(t * math.pi * 3 - phase) * (amp * 0.35);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant TopoContourPainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}
