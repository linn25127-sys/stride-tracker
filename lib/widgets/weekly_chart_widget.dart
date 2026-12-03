import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/activity_data.dart';
import '../theme/tracker_theme.dart';

class WeeklyChartWidget extends StatefulWidget {
  const WeeklyChartWidget({super.key, required this.stats});

  final List<DailyStepStat> stats;

  @override
  State<WeeklyChartWidget> createState() => _WeeklyChartWidgetState();
}

class _WeeklyChartWidgetState extends State<WeeklyChartWidget> {
  int _selectedIndex = 6; // Default highlight: Sun (Today)

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxSteps = math.max(
      12000,
      widget.stats.map((s) => s.steps).reduce(math.max),
    );
    final selected =
        widget.stats[_selectedIndex.clamp(0, widget.stats.length - 1)];
    final goalsHit = widget.stats.where((s) => s.hitTarget).length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: TrackerColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: TrackerColors.surfaceBorder.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Weekly Progress', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 2),
                  Text(
                    '$goalsHit of 7 days hit 10k target',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: TrackerColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected.hitTarget
                        ? TrackerColors.emerald.withValues(alpha: 0.5)
                        : TrackerColors.surfaceBorder,
                  ),
                ),
                child: Text(
                  '${selected.day}: ${formatWithCommas(selected.steps)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: selected.hitTarget
                        ? TrackerColors.emerald
                        : TrackerColors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // 7-day bar chart (Mon - Sun)
          SizedBox(
            height: 152,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(widget.stats.length, (i) {
                final item = widget.stats[i];
                final isSelected = i == _selectedIndex;
                final barHeight = math.max(
                  14.0,
                  (item.steps / maxSteps) * 106.0,
                );

                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedIndex = i);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (item.hitTarget)
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 13,
                            color: TrackerColors.emerald,
                          )
                        else
                          const SizedBox(height: 13),
                        const SizedBox(height: 5),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeOutCubic,
                          width: isSelected ? 24 : 18,
                          height: barHeight,
                          decoration: BoxDecoration(
                            gradient: item.hitTarget
                                ? TrackerColors.primaryGradient
                                : null,
                            color: item.hitTarget
                                ? null
                                : (isSelected
                                      ? TrackerColors.cyan.withValues(
                                          alpha: 0.65,
                                        )
                                      : TrackerColors.surfaceBorder.withValues(
                                          alpha: 0.75,
                                        )),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: item.hitTarget && isSelected
                                ? [
                                    BoxShadow(
                                      color: TrackerColors.emerald.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          item.day,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? TrackerColors.textPrimary
                                : TrackerColors.textSecondary,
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
    );
  }
}
