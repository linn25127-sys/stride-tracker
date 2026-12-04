import 'package:material_ui/material_ui.dart';

import '../theme/stride_theme.dart';

/// Geometric Volt Lime running-stride emblem with animated speed trails & ripple pulse.
class RunnerEmblem extends StatelessWidget {
  const RunnerEmblem({super.key, required this.pulse, this.size = 128});

  /// 0.0 to 1.0 animation value driving ripple & speed trail motion
  final double pulse;
  final double size;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _RunnerEmblemPainter(pulse: pulse)),
      ),
    );
  }
}

class _RunnerEmblemPainter extends CustomPainter {
  _RunnerEmblemPainter({required this.pulse});

  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.52, h * 0.50);

    // Concentric ripple echoes during sensor sync
    for (var i = 0; i < 3; i++) {
      final t = ((pulse + i * 0.33) % 1.0);
      final r = w * (0.28 + 0.32 * t);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = StrideColors.volt.withValues(alpha: (1.0 - t) * 0.16)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    // Motion speed-trail slashes behind runner
    final trailPaint = Paint()
      ..color = StrideColors.volt.withValues(alpha: 0.65)
      ..strokeWidth = w * 0.022
      ..strokeCap = StrokeCap.round;

    final shift = (pulse - 0.5) * w * 0.03;
    canvas.drawLine(
      Offset(w * 0.16 + shift, h * 0.60),
      Offset(w * 0.34 + shift, h * 0.42),
      trailPaint,
    );
    canvas.drawLine(
      Offset(w * 0.12 + shift, h * 0.72),
      Offset(w * 0.32 + shift, h * 0.52),
      trailPaint..color = StrideColors.volt.withValues(alpha: 0.42),
    );
    canvas.drawLine(
      Offset(w * 0.22 + shift, h * 0.76),
      Offset(w * 0.35 + shift, h * 0.63),
      trailPaint..color = StrideColors.volt.withValues(alpha: 0.28),
    );

    // Crisp geometric Volt Lime runner figure
    final fill = Paint()
      ..color = StrideColors.volt
      ..style = PaintingStyle.fill;

    // Head
    canvas.drawCircle(Offset(w * 0.69, h * 0.22), w * 0.072, fill);

    // Torso & forward stride limbs
    final stroke = Paint()
      ..color = StrideColors.volt
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.092
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Spine
    canvas.drawLine(
      Offset(w * 0.61, h * 0.36),
      Offset(w * 0.49, h * 0.56),
      stroke,
    );

    // Leading arm
    final frontArm = Path()
      ..moveTo(w * 0.60, h * 0.38)
      ..lineTo(w * 0.73, h * 0.46)
      ..lineTo(w * 0.80, h * 0.35);
    canvas.drawPath(frontArm, stroke..strokeWidth = w * 0.068);

    // Back arm
    final backArm = Path()
      ..moveTo(w * 0.59, h * 0.38)
      ..lineTo(w * 0.44, h * 0.34)
      ..lineTo(w * 0.35, h * 0.45);
    canvas.drawPath(backArm, stroke);

    // Front leg
    final frontLeg = Path()
      ..moveTo(w * 0.49, h * 0.56)
      ..lineTo(w * 0.64, h * 0.66)
      ..lineTo(w * 0.54, h * 0.84);
    canvas.drawPath(frontLeg, stroke..strokeWidth = w * 0.076);

    // Back leg
    final backLeg = Path()
      ..moveTo(w * 0.49, h * 0.56)
      ..lineTo(w * 0.36, h * 0.70)
      ..lineTo(w * 0.26, h * 0.85);
    canvas.drawPath(backLeg, stroke);
  }

  @override
  bool shouldRepaint(covariant _RunnerEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse;
}
