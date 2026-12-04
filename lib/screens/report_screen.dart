import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../state/walkly_state.dart';
import '../theme/walkly_theme.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key, required this.state});

  final WalklyState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = state.weeklySteps;
    const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final maxData = data.fold<int>(0, math.max);
    final maxVal = math.max(state.dailyGoal, maxData);
    final selIdx = state.selectedReportDay;
    final total = state.totalWeeklySteps;
    final weeklyTarget = state.reportMonthly
        ? state.dailyGoal * 30
        : state.dailyGoal * 7;
    final pct = weeklyTarget > 0
        ? ((total / weeklyTarget) * 100).round().clamp(0, 100)
        : 0;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: [
        Text(
          state.reportMonthly ? 'Monthly Report' : 'Weekly Report',
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 18),

        // Week / Month Segmented Pill Toggle
        Center(
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: WalklyColors.surfaceSoft,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SegBtn(
                  label: 'Week',
                  selected: !state.reportMonthly,
                  onTap: () => state.setReportMonthly(false),
                ),
                _SegBtn(
                  label: 'Month',
                  selected: state.reportMonthly,
                  onTap: () => state.setReportMonthly(true),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),

        // Real Total Steps + Goal Progress Status
        Center(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    fmtNum(total),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.2,
                      color: WalklyColors.ink,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'steps',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: WalklyColors.inkMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                total == 0
                    ? 'Start walking to record your activity'
                    : '$pct% of ${state.reportMonthly ? "monthly" : "weekly"} goal',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: total == 0 ? WalklyColors.inkMuted : WalklyColors.mint,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Floating Selected Tooltip Pill
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: walklyCardDecoration(radius: 14),
            child: Text(
              '${dayLabels[selIdx]}: ${fmtNum(data[selIdx])}',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: WalklyColors.ink,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Dashed Target Line + Coral Rounded Bars
        SizedBox(
          height: 196,
          child: Stack(
            children: [
              Positioned(
                top: 22,
                left: 0,
                right: 0,
                child: Row(
                  children: [
                    Text(
                      '${(state.dailyGoal / 1000).toStringAsFixed(0)}k',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: WalklyColors.inkMuted,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: CustomPaint(
                        size: const Size(double.infinity, 2),
                        painter: _DashedLinePainter(),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 22, top: 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(data.length, (i) {
                    final v = data[i];
                    final selected = i == selIdx;
                    final h = v == 0
                        ? 10.0
                        : math.max(18.0, (v / maxVal) * 144.0);
                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => state.setSelectedReportDay(i),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOutCubic,
                              width: selected ? 24 : 20,
                              height: h,
                              decoration: BoxDecoration(
                                color: v == 0 ? WalklyColors.surfaceSoft : null,
                                gradient: v == 0
                                    ? null
                                    : LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: selected
                                            ? const [
                                                WalklyColors.coral,
                                                WalklyColors.coralLight,
                                              ]
                                            : [
                                                WalklyColors.coral.withValues(
                                                  alpha: 0.78,
                                                ),
                                                WalklyColors.coralLight
                                                    .withValues(alpha: 0.78),
                                              ],
                                      ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              dayLabels[i],
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: selected
                                    ? WalklyColors.ink
                                    : WalklyColors.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Daily Average Card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: walklyCardDecoration(radius: 20),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: WalklyColors.coralSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.directions_run_rounded,
                  color: WalklyColors.coral,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              const Text(
                'Daily Average',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: WalklyColors.inkMuted,
                ),
              ),
              const Spacer(),
              Text(
                '${fmtNum(state.dailyAverageSteps)} steps',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: WalklyColors.ink,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Total Distance Card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: walklyCardDecoration(radius: 20),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: WalklyColors.blueSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.route_rounded,
                  color: WalklyColors.blue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              const Text(
                'Total Distance',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: WalklyColors.inkMuted,
                ),
              ),
              const Spacer(),
              Text(
                '${state.totalWeeklyKm.toStringAsFixed(1)} km',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: WalklyColors.ink,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SegBtn extends StatelessWidget {
  const _SegBtn({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? WalklyColors.ink : WalklyColors.inkMuted,
          ),
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = WalklyColors.coral.withValues(alpha: 0.45)
      ..strokeWidth = 1.2;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + 5, 0), paint);
      x += 9;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) => false;
}
