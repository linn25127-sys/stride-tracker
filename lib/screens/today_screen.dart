import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../state/walkly_state.dart';
import '../theme/walkly_theme.dart';
import '../widgets/horseshoe_step_arc.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.state});

  final WalklyState state;

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _dateString() {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final now = DateTime.now();
    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const activeSlots = [
      0.22,
      0.08,
      0.42,
      0.72,
      0.34,
      0.86,
      0.92,
      0.76,
      0.24,
      0.40,
      0.16,
    ];

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
      children: [
        // Header Row
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _greeting(),
                    style: theme.textTheme.titleLarge?.copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: 2),
                  Text(_dateString(), style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            IconButton(
              onPressed: () {
                HapticFeedback.selectionClick();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: WalklyColors.ink,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    content: Text(
                      state.stepsRemaining > 0
                          ? '${fmtNum(state.stepsRemaining)} steps left to hit your daily goal!'
                          : 'Daily step goal reached! Great job!',
                    ),
                  ),
                );
              },
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: WalklyColors.ink,
              ),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () => state.setTab(3),
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: WalklyColors.coralSoft,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.person_rounded,
                  color: WalklyColors.coral,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Hero Horseshoe Step Arc Card
        HorseshoeStepArc(
          steps: state.todaySteps,
          goal: state.dailyGoal,
          streakDays: state.streakDays,
        ),
        const SizedBox(height: 14),

        // 3 Semantic Stat Cards (kcal, km, min)
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.local_fire_department_rounded,
                iconColor: WalklyColors.coral,
                bgColor: WalklyColors.coralSoft,
                value: '${state.caloriesKcal}',
                unit: 'kcal',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.location_on_rounded,
                iconColor: WalklyColors.blue,
                bgColor: WalklyColors.blueSoft,
                value: state.distanceKm.toStringAsFixed(1),
                unit: 'km',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.timer_rounded,
                iconColor: WalklyColors.mint,
                bgColor: WalklyColors.mintSoft,
                value: '${state.activeMinutes}',
                unit: 'min',
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Active Hours Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: walklyCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Active Hours', style: theme.textTheme.titleMedium),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      state.addSteps(50);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: WalklyColors.coralSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        '+50 Walk',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: WalklyColors.coral,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 70,
                child: Row(
                  children: List.generate(activeSlots.length, (i) {
                    final v = activeSlots[i];
                    final isMint = i == 8 || i == 9;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Container(
                          height: 66,
                          decoration: BoxDecoration(
                            color: WalklyColors.surfaceSoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor: v,
                            widthFactor: 1.0,
                            child: Container(
                              decoration: BoxDecoration(
                                color: isMint
                                    ? WalklyColors.mint
                                    : WalklyColors.coral,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 8),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '08',
                    style: TextStyle(
                      fontSize: 11,
                      color: WalklyColors.inkMuted,
                    ),
                  ),
                  Text(
                    '10',
                    style: TextStyle(
                      fontSize: 11,
                      color: WalklyColors.inkMuted,
                    ),
                  ),
                  Text(
                    '12',
                    style: TextStyle(
                      fontSize: 11,
                      color: WalklyColors.inkMuted,
                    ),
                  ),
                  Text(
                    '15',
                    style: TextStyle(
                      fontSize: 11,
                      color: WalklyColors.inkMuted,
                    ),
                  ),
                  Text(
                    '18',
                    style: TextStyle(
                      fontSize: 11,
                      color: WalklyColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.value,
    required this.unit,
  });

  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      decoration: walklyCardDecoration(radius: 22),
      child: Column(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: WalklyColors.ink,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            unit,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: WalklyColors.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
