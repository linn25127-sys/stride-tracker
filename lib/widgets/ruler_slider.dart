import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/walkly_theme.dart';

/// Play Store tactile horizontal ruler tick slider matching Walkly's Weight & Height cards.
class RulerTickSlider extends StatelessWidget {
  const RulerTickSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  void _updateFromDx(double dx, double width) {
    final ratio = (dx / width).clamp(0.0, 1.0);
    final next = (min + ratio * (max - min)).round();
    if (next != value) {
      HapticFeedback.selectionClick();
      onChanged(next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ratio = ((value - min) / (max - min)).clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragUpdate: (d) => _updateFromDx(d.localPosition.dx, w),
          onTapDown: (d) => _updateFromDx(d.localPosition.dx, w),
          child: SizedBox(
            height: 36,
            width: w,
            child: CustomPaint(painter: _RulerPainter(ratio: ratio)),
          ),
        );
      },
    );
  }
}

class _RulerPainter extends CustomPainter {
  _RulerPainter({required this.ratio});

  final double ratio;

  @override
  void paint(Canvas canvas, Size size) {
    const tickCount = 29;
    final spacing = (size.width - 16) / (tickCount - 1);
    final midY = size.height / 2;

    for (var i = 0; i < tickCount; i++) {
      final x = 8.0 + i * spacing;
      final isMajor = i % 5 == 0;
      final tickH = isMajor ? 16.0 : 10.0;
      canvas.drawLine(
        Offset(x, midY - tickH / 2),
        Offset(x, midY + tickH / 2),
        Paint()
          ..color = const Color(0xFFD4D7E0)
          ..strokeWidth = isMajor ? 1.8 : 1.3
          ..strokeCap = StrokeCap.round,
      );
    }

    // Active Coral capsule indicator thumb
    final thumbX = 8.0 + ratio * (size.width - 16);
    final thumbRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(thumbX, midY), width: 8, height: 26),
      const Radius.circular(4),
    );
    canvas.drawRRect(thumbRect, Paint()..color = WalklyColors.coral);
  }

  @override
  bool shouldRepaint(covariant _RulerPainter oldDelegate) =>
      oldDelegate.ratio != ratio;
}
