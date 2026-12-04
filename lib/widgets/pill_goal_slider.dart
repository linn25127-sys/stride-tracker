import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/walkly_theme.dart';

/// Smooth thick Coral rounded pill slider with -/+ buttons (zero stock dotted slider).
class PillGoalSlider extends StatelessWidget {
  const PillGoalSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
  });

  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  void _drag(double dx, double width) {
    final ratio = (dx / width).clamp(0.0, 1.0);
    final raw = min + ratio * (max - min);
    final snapped = ((raw / step).round() * step).clamp(min, max);
    if (snapped != value) {
      HapticFeedback.selectionClick();
      onChanged(snapped);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ratio = ((value - min) / (max - min)).clamp(0.0, 1.0);
    return Row(
      children: [
        _CircleStepBtn(
          icon: Icons.remove_rounded,
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged((value - step).clamp(min, max));
          },
        ),
        const SizedBox(width: 12),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final w = box.maxWidth;
              final thumbX = (ratio * (w - 28)).clamp(0.0, w - 28);
              return GestureDetector(
                onHorizontalDragUpdate: (d) => _drag(d.localPosition.dx, w),
                onTapDown: (d) => _drag(d.localPosition.dx, w),
                child: Container(
                  height: 30,
                  decoration: BoxDecoration(
                    color: WalklyColors.coral.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      FractionallySizedBox(
                        widthFactor: ratio.clamp(0.12, 1.0),
                        child: Container(
                          height: 30,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                WalklyColors.coral,
                                WalklyColors.coralLight,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),
                      Positioned(
                        left: thumbX + 3,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.14),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 12),
        _CircleStepBtn(
          icon: Icons.add_rounded,
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged((value + step).clamp(min, max));
          },
        ),
      ],
    );
  }
}

class _CircleStepBtn extends StatelessWidget {
  const _CircleStepBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: const BoxDecoration(
          color: WalklyColors.surfaceSoft,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 19, color: WalklyColors.ink),
      ),
    );
  }
}
