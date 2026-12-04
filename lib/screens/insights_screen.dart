import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../state/stride_state.dart';
import '../theme/stride_theme.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.state});

  final StrideState state;

  @override
  Widget build(BuildContext context) {
    final days = state.weekDays;
    final maxSteps = math.max(
      state.dailyGoal,
      days.map((d) => d.steps).reduce(math.max),
    );
    final selectedDay = days[state.selectedChartIndex];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bold Editorial Weekly Header
          Text(
            '${formatSteps(state.totalWeeklySteps)} steps\nthis week',
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w900,
              letterSpacing: -1.3,
              color: StrideColors.white,
              height: 1.08,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: StrideColors.voltMuted,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'Personal Best',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: StrideColors.volt,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${selectedDay.label}: ${formatSteps(selectedDay.steps)}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: StrideColors.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Monochrome + Kinetic Volt Rounded Vertical Bar Chart
          SizedBox(
            height: 200,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(days.length, (i) {
                final d = days[i];
                final hit = d.steps >= state.dailyGoal;
                final selected = i == state.selectedChartIndex;
                final h = math.max(24.0, (d.steps / maxSteps) * 160.0);

                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => state.setSelectedChartIndex(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          width: selected ? 26 : 20,
                          height: h,
                          decoration: BoxDecoration(
                            color: hit
                                ? StrideColors.volt
                                : (selected
                                      ? StrideColors.white
                                      : StrideColors.graphiteLight),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          d.letter,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: selected
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: selected
                                ? StrideColors.white
                                : StrideColors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 24),

          // 7-Day Checkmark Streak Strip Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              color: StrideColors.graphite,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: StrideColors.hairline),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(days.length, (i) {
                final d = days[i];
                final hit = d.steps >= state.dailyGoal;
                final isBest = i == 5;
                return Column(
                  children: [
                    Text(
                      d.letter,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: StrideColors.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isBest
                            ? StrideColors.volt
                            : (hit
                                  ? StrideColors.voltMuted
                                  : StrideColors.graphiteLight),
                        shape: BoxShape.circle,
                      ),
                      child: hit
                          ? Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: isBest
                                  ? StrideColors.inkOnVolt
                                  : StrideColors.volt,
                            )
                          : null,
                    ),
                  ],
                );
              }),
            ),
          ),
          const SizedBox(height: 14),

          // 7-Day Trend Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: StrideColors.graphite,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: StrideColors.hairline),
            ),
            child: const Row(
              children: [
                Text(
                  '7-Day Trend',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: StrideColors.white,
                  ),
                ),
                Spacer(),
                Icon(
                  Icons.north_east_rounded,
                  color: StrideColors.volt,
                  size: 20,
                ),
                SizedBox(width: 4),
                Text(
                  '+12%',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: StrideColors.volt,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
