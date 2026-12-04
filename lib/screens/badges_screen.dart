import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../state/walkly_state.dart';
import '../theme/walkly_theme.dart';
import '../widgets/pill_goal_slider.dart';

class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key, required this.state});

  final WalklyState state;

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> {
  late int _draftGoal;

  @override
  void initState() {
    super.initState();
    _draftGoal = widget.state.dailyGoal;
  }

  @override
  void didUpdateWidget(covariant BadgesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.dailyGoal != widget.state.dailyGoal) {
      _draftGoal = widget.state.dailyGoal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = widget.state;

    // Real milestone unlock rules (zero false unlocks at 0 steps)
    final badges = [
      (
        'First\n100 Steps',
        Icons.directions_walk_rounded,
        WalklyColors.mint,
        s.todaySteps >= 100 || s.totalWeeklySteps >= 100,
      ),
      (
        '5K Mover',
        Icons.bolt_rounded,
        WalklyColors.coral,
        s.todaySteps >= 5000 || s.weeklySteps.any((v) => v >= 5000),
      ),
      (
        '10K Club',
        Icons.emoji_events_rounded,
        WalklyColors.amber,
        s.todaySteps >= 10000 || s.weeklySteps.any((v) => v >= 10000),
      ),
      (
        'Hydration\nPro',
        Icons.water_drop_rounded,
        WalklyColors.blue,
        s.waterCups >= s.waterGoalCups,
      ),
      (
        '7-Day\nStreak',
        Icons.local_fire_department_rounded,
        WalklyColors.coral,
        s.streakDays >= 7,
      ),
      (
        '50 km\nExplorer',
        Icons.public_rounded,
        WalklyColors.blue,
        s.lifetimeKm >= 50.0,
      ),
    ];

    final unlockedCount = badges.where((b) => b.$4).length;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: [
        Text('Milestones & Goals', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 18),

        // Badges & Achievements Grid Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: walklyCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Badges & Achievements',
                    style: theme.textTheme.titleMedium,
                  ),
                  const Spacer(),
                  Text(
                    '$unlockedCount / ${badges.length}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: WalklyColors.coral,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: badges.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 18,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemBuilder: (context, i) {
                  final b = badges[i];
                  final unlocked = b.$4;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: unlocked
                              ? LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [b.$3.withValues(alpha: 0.85), b.$3],
                                )
                              : null,
                          color: unlocked ? null : WalklyColors.surfaceSoft,
                          boxShadow: unlocked
                              ? [
                                  BoxShadow(
                                    color: b.$3.withValues(alpha: 0.28),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: Icon(
                          unlocked ? b.$2 : Icons.lock_outline_rounded,
                          color: unlocked
                              ? Colors.white
                              : WalklyColors.inkMuted,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        b.$1,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: unlocked
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: unlocked
                              ? WalklyColors.ink
                              : WalklyColors.inkMuted,
                          height: 1.2,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Daily Goal Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: walklyCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Daily Goal', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  '${fmtNum(_draftGoal)} steps',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    color: WalklyColors.ink,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              PillGoalSlider(
                value: _draftGoal,
                min: 3000,
                max: 20000,
                step: 500,
                onChanged: (v) => setState(() => _draftGoal = v),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: WalklyColors.surfaceSoft,
                    foregroundColor: WalklyColors.ink,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    widget.state.setDailyGoal(_draftGoal);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: WalklyColors.ink,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        content: Text(
                          'Daily goal updated to ${fmtNum(_draftGoal)} steps',
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    'Save Goal',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
