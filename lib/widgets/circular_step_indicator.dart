import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/activity_data.dart';
import '../theme/tracker_theme.dart';

class CircularStepIndicator extends StatefulWidget {
  const CircularStepIndicator({
    super.key,
    required this.steps,
    required this.goal,
    required this.streakDays,
  });

  final int steps;
  final int goal;
  final int streakDays;

  @override
  State<CircularStepIndicator> createState() => _CircularStepIndicatorState();
}

class _CircularStepIndicatorState extends State<CircularStepIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _progressAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _progressAnim = Tween<double>(
      begin: 0.0,
      end: (widget.steps / widget.goal).clamp(0.0, 1.0),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant CircularStepIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.steps != widget.steps || oldWidget.goal != widget.goal) {
      final oldVal = _progressAnim.value;
      _progressAnim =
          Tween<double>(
            begin: oldVal,
            end: (widget.steps / widget.goal).clamp(0.0, 1.0),
          ).animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
          );
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
      decoration: BoxDecoration(
        color: TrackerColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: TrackerColors.surfaceBorder.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        children: [
          // Top Badges Row: Percentage Completed + Flame Streak
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: TrackerColors.emerald.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: TrackerColors.emerald.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.trending_up_rounded,
                      size: 14,
                      color: TrackerColors.emerald,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${((widget.steps / widget.goal) * 100).round()}% Complete',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: TrackerColors.emerald,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: TrackerColors.amber.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: TrackerColors.amber.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      size: 15,
                      color: TrackerColors.amber,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.streakDays}-day streak',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: TrackerColors.amber,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Central Animated Circular Progress Ring
          AnimatedBuilder(
            animation: _progressAnim,
            builder: (context, _) {
              final animatedSteps = (widget.goal * _progressAnim.value)
                  .round()
                  .clamp(0, widget.steps);
              return SizedBox(
                width: 224,
                height: 224,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(224, 224),
                      painter: _StepRingPainter(progress: _progressAnim.value),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            gradient: TrackerColors.primaryGradient,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.directions_walk_rounded,
                            color: Color(0xFF0F172A),
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          formatWithCommas(animatedSteps),
                          style: const TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.2,
                            color: TrackerColors.textPrimary,
                            height: 1.05,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '/ ${formatWithCommas(widget.goal)} steps',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StepRingPainter extends CustomPainter {
  _StepRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 16.0;
    final radius = (size.width - strokeWidth) / 2 - 4;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Subtle track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = TrackerColors.background.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (progress <= 0.002) return;

    final sweep = progress.clamp(0.0, 1.0) * 2 * math.pi;

    // Soft neon glow under arc
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: 3 * math.pi / 2,
          colors: const [
            TrackerColors.emerald,
            TrackerColors.cyan,
            TrackerColors.emerald,
          ],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 6
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Crisp foreground gradient arc
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [TrackerColors.emerald, TrackerColors.cyan],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _StepRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
