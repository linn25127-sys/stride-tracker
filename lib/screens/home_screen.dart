import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../state/stride_state.dart';
import '../theme/stride_theme.dart';
import '../widgets/segmented_progress_bar.dart';
import '../widgets/topo_background.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.state});

  final StrideState state;

  @override
  Widget build(BuildContext context) {
    final days = state.weekDays;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top 7-Day Micro-Ring Calendar Strip (M T W T F S S)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(days.length, (i) {
              final d = days[i];
              final isToday = i == 6;
              final ratio = (d.steps / state.dailyGoal).clamp(0.0, 1.0);
              return Column(
                children: [
                  Text(
                    d.letter,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                      color: isToday
                          ? StrideColors.white
                          : StrideColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 34,
                    height: 34,
                    child: CustomPaint(
                      painter: _MicroRingPainter(
                        progress: ratio,
                        highlight: isToday || ratio >= 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isToday ? StrideColors.volt : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 20),

          // Hero Topographic Bento Card (8,420 steps + Segmented Volt Bar)
          Container(
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: StrideColors.graphite,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: StrideColors.hairline),
            ),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: CustomPaint(
                    painter: TopoContourPainter(opacity: 0.055),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            formatSteps(state.todaySteps),
                            style: const TextStyle(
                              fontSize: 54,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -2.2,
                              color: StrideColors.white,
                              height: 1.0,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'steps',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: StrideColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SegmentedStrideBar(
                        progress: state.todayProgress,
                        segments: 7,
                        height: 13,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(
                            '${state.todayPercent}% of ${formatSteps(state.dailyGoal)}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: StrideColors.volt,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: StrideColors.obsidian.withValues(
                                alpha: 0.7,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: StrideColors.hairline),
                            ),
                            child: Text(
                              'Brisk Walk • ${state.cadenceSpm} spm',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: StrideColors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Asymmetric Bento Grid (Volt Lime Calories + Stacked Distance & Active)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left Tall Volt Lime Hero Tile (384 kcal + sparkline)
                Expanded(
                  flex: 11,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: StrideColors.volt,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${state.caloriesKcal}',
                          style: const TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.6,
                            color: StrideColors.inkOnVolt,
                            height: 1.0,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'kcal',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: StrideColors.inkOnVolt,
                          ),
                        ),
                        const Spacer(),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 58,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _SparklinePainter(
                              color: StrideColors.inkOnVolt,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Right Stacked Pair (6.2 km route + 54 min Active)
                Expanded(
                  flex: 11,
                  child: Column(
                    children: [
                      // Distance Card with stylized Volt route squiggle
                      Expanded(
                        child: GestureDetector(
                          onTap: () => state.setTab(1),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: StrideColors.graphite,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: StrideColors.hairline),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        state.distanceKm.toStringAsFixed(1),
                                        style: const TextStyle(
                                          fontSize: 30,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -1.0,
                                          color: StrideColors.white,
                                          height: 1.0,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'km',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: StrideColors.inkMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  width: 48,
                                  height: 52,
                                  child: CustomPaint(
                                    painter: _MiniRoutePainter(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Active Minutes Card
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: StrideColors.graphite,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: StrideColors.hairline),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    '${state.activeMinutes}',
                                    style: const TextStyle(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -1.0,
                                      color: StrideColors.white,
                                      height: 1.0,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  const Text(
                                    'min',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: StrideColors.white,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Active',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: StrideColors.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Sensor Permission Banner if needed
          if (!state.sensorStatus.hasPermission &&
              state.sensorStatus.hasHardware) ...[
            const SizedBox(height: 14),
            GestureDetector(
              onTap: state.requestSensorPermission,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: StrideColors.graphite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: StrideColors.volt.withValues(alpha: 0.45),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.sensors_rounded,
                      color: StrideColors.volt,
                      size: 20,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Tap to enable live hardware step sensor',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: StrideColors.white,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: StrideColors.volt,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MicroRingPainter extends CustomPainter {
  _MicroRingPainter({required this.progress, required this.highlight});

  final double progress;
  final bool highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2.5;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = StrideColors.hairline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );
    if (progress > 0.02) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        progress * 2 * math.pi,
        false,
        Paint()
          ..color = highlight ? StrideColors.volt : StrideColors.inkMuted
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MicroRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.highlight != highlight;
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pts = [
      Offset(size.width * 0.08, size.height * 0.90),
      Offset(size.width * 0.28, size.height * 0.62),
      Offset(size.width * 0.48, size.height * 0.72),
      Offset(size.width * 0.70, size.height * 0.30),
      Offset(size.width * 0.92, size.height * 0.14),
    ];
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(pts.first, 4.0, Paint()..color = color);
    canvas.drawCircle(pts.last, 4.0, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) => false;
}

class _MiniRoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.18, size.height * 0.85)
      ..lineTo(size.width * 0.45, size.height * 0.65)
      ..lineTo(size.width * 0.38, size.height * 0.36)
      ..lineTo(size.width * 0.78, size.height * 0.16);
    canvas.drawPath(
      path,
      Paint()
        ..color = StrideColors.volt
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(
      Offset(size.width * 0.18, size.height * 0.85),
      3.5,
      Paint()..color = StrideColors.white,
    );
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.16),
      3.5,
      Paint()..color = StrideColors.volt,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniRoutePainter oldDelegate) => false;
}
