import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../state/walkly_state.dart';
import '../theme/walkly_theme.dart';
import 'walkly_sneaker_icon.dart';

/// Spacious rounded Coral-to-Orange horseshoe step arc with zero text overlap,
/// custom sneaker emblem, live Tracking/Pause pill, and streak chip.
class HorseshoeStepArc extends StatelessWidget {
  const HorseshoeStepArc({
    super.key,
    required this.steps,
    required this.goal,
    required this.streakDays,
    required this.isPaused,
    required this.onTogglePause,
  });

  final int steps;
  final int goal;
  final int streakDays;
  final bool isPaused;
  final VoidCallback onTogglePause;

  @override
  Widget build(BuildContext context) {
    final progress = goal > 0 ? (steps / goal).clamp(0.0, 1.0) : 0.0;
    final remaining = (goal - steps).clamp(0, goal);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: walklyCardDecoration(radius: 26),
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: progress),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, animProg, _) {
              return SizedBox(
                width: 256,
                height: 214,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(256, 214),
                      painter: _HorseshoePainter(
                        progress: animProg,
                        isPaused: isPaused,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          WalklySneakerIcon(
                            size: 32,
                            color: WalklyColors.ink,
                            accentColor: isPaused
                                ? WalklyColors.amber
                                : WalklyColors.coral,
                          ),
                          const SizedBox(height: 6),
                          TweenAnimationBuilder<int>(
                            tween: IntTween(begin: steps, end: steps),
                            duration: const Duration(milliseconds: 350),
                            builder: (context, val, _) {
                              return Text(
                                fmtNum(val),
                                style: const TextStyle(
                                  fontSize: 42,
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
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: remaining > 0
                                  ? WalklyColors.inkMuted
                                  : WalklyColors.mint,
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
          const SizedBox(height: 6),
          // Interactive Tracking / Pause Pill + Streak Pill
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              GestureDetector(
                onTap: onTogglePause,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: isPaused
                        ? WalklyColors.amberSoft
                        : WalklyColors.mintSoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: isPaused
                              ? WalklyColors.amber
                              : WalklyColors.mint,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        isPaused ? 'Paused • Resume' : 'Tracking • Pause',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: isPaused
                              ? WalklyColors.amber
                              : WalklyColors.mint,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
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
        ],
      ),
    );
  }
}

class _HorseshoePainter extends CustomPainter {
  _HorseshoePainter({required this.progress, required this.isPaused});

  final double progress;
  final bool isPaused;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.56);
    const strokeW = 16.0;
    final radius = size.width * 0.43;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // 236-degree wide horseshoe so bottom label has ample clearance
    const startAngle = 152 * math.pi / 180;
    const totalSweep = 236 * math.pi / 180;

    // Soft peach track
    canvas.drawArc(
      rect,
      startAngle,
      totalSweep,
      false,
      Paint()
        ..color = (isPaused ? WalklyColors.amber : WalklyColors.coral)
            .withValues(alpha: 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round,
    );

    if (progress <= 0.002) return;

    canvas.drawArc(
      rect,
      startAngle,
      totalSweep * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: isPaused
              ? const [WalklyColors.amber, Color(0xFFFBBF24)]
              : const [WalklyColors.coral, WalklyColors.coralLight],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _HorseshoePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isPaused != isPaused;
}
