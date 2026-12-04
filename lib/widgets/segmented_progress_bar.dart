import 'package:material_ui/material_ui.dart';

import '../theme/stride_theme.dart';

/// Slanted kinetic Volt Lime segmented progress bar matching STRIDE preview.
class SegmentedStrideBar extends StatelessWidget {
  const SegmentedStrideBar({
    super.key,
    required this.progress,
    this.segments = 8,
    this.height = 12,
  });

  final double progress;
  final int segments;
  final double height;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SegmentedBarPainter(progress: clamped, segments: segments),
      ),
    );
  }
}

class _SegmentedBarPainter extends CustomPainter {
  _SegmentedBarPainter({required this.progress, required this.segments});

  final double progress;
  final int segments;

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 5.0;
    const skew = 4.0;
    final totalGap = gap * (segments - 1);
    final segW = (size.width - totalGap - skew) / segments;
    final filledExact = progress * segments;

    for (var i = 0; i < segments; i++) {
      final x = i * (segW + gap);
      final path = Path()
        ..moveTo(x + skew, 0)
        ..lineTo(x + segW + skew, 0)
        ..lineTo(x + segW, size.height)
        ..lineTo(x, size.height)
        ..close();

      // Track
      canvas.drawPath(path, Paint()..color = StrideColors.graphiteLight);

      // Fill fraction
      final fillFraction = (filledExact - i).clamp(0.0, 1.0);
      if (fillFraction > 0.01) {
        final fw = segW * fillFraction;
        final fillPath = Path()
          ..moveTo(x + skew, 0)
          ..lineTo(x + fw + skew, 0)
          ..lineTo(x + fw, size.height)
          ..lineTo(x, size.height)
          ..close();
        canvas.drawPath(fillPath, Paint()..color = StrideColors.volt);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentedBarPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
