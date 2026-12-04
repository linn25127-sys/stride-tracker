import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../state/walkly_state.dart';
import '../theme/walkly_theme.dart';

/// Thick rounded Coral-to-Orange horseshoe step arc with smooth rolling odometer digits.
class HorseshoeStepArc extends StatelessWidget {
  const HorseshoeStepArc({
    super.key,
    required this.steps,
    required this.goal,
    required this.streakDays,
  });

  final int steps;
  final int goal;
  final int streakDays;

  @override
  Widget build(BuildContext context) {
    final progress = (steps / goal).clamp(0.0, 1.0);
    final remaining = (goal - steps).clamp(0, goal);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: walklyCardDecoration(radius: 26),
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: progress),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, animProg, _) {
              return SizedBox(
                width: 224,
                height: 192,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(224, 192),
                      painter: _HorseshoePainter(progress: animProg),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.directions_run_rounded,
                            size: 30,
                            color: WalklyColors.ink,
                          ),
                          const SizedBox(height: 6),
                          TweenAnimationBuilder<int>(
                            tween: IntTween(begin: 0, end: steps),
                            duration: const Duration(milliseconds: 700),
                            curve: Curves.easeOutCubic,
                            builder: (context, val, _) {
                              return Text(
                                fmtNum(val),
                                style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1.4,
                                  color: WalklyColors.ink,
                                  height: 1.02,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 6),
                          Text(
                            remaining > 0
                                ? 'Goal: ${fmtNum(goal)} • ${fmtNum(remaining)} to go'
                                : 'Goal ${fmtNum(goal)} Reached!',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: WalklyColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: WalklyColors.coralSoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$streakDays-Day Streak \u{1F525}',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: WalklyColors.coral,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HorseshoePainter extends CustomPainter {
  _HorseshoePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.57);
    const strokeW = 16.0;
    final radius = size.width * 0.42;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // 230-degree horseshoe starting from bottom-left (155 deg)
    const startAngle = 155 * math.pi / 180;
    const totalSweep = 230 * math.pi / 180;

    // Soft peach track
    canvas.drawArc(
      rect,
      startAngle,
      totalSweep,
      false,
      Paint()
        ..color = WalklyColors.coral.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round,
    );

    if (progress <= 0.005) return;

    canvas.drawArc(
      rect,
      startAngle,
      totalSweep * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [WalklyColors.coral, WalklyColors.coralLight],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _HorseshoePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
