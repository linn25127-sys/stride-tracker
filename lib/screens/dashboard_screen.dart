import 'package:material_ui/material_ui.dart';

import '../models/activity_data.dart';
import '../theme/tracker_theme.dart';
import '../widgets/circular_step_indicator.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/header_widget.dart';
import '../widgets/metric_cards_row.dart';
import '../widgets/weekly_chart_widget.dart';

class ActivityDashboardScreen extends StatefulWidget {
  const ActivityDashboardScreen({super.key});

  @override
  State<ActivityDashboardScreen> createState() =>
      _ActivityDashboardScreenState();
}

class _ActivityDashboardScreenState extends State<ActivityDashboardScreen> {
  int _selectedTab = 0;
  bool _hasUnreadNotifications = true;
  final ActivitySnapshot _data = ActivitySnapshot.sample;

  void _onNotificationTap() {
    setState(() => _hasUnreadNotifications = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: TrackerColors.surface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: const Text(
          'You are only 1,568 steps away from today\'s 10,000-step goal!',
          style: TextStyle(color: TrackerColors.textPrimary),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            IndexedStack(
              index: _selectedTab,
              children: [
                _HomeTab(
                  data: _data,
                  hasUnread: _hasUnreadNotifications,
                  onNotificationTap: _onNotificationTap,
                ),
                _TrendsTab(data: _data),
                const _ChallengesTab(),
                _ProfileTab(data: _data),
              ],
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: FloatingFitnessNavBar(
                currentIndex: _selectedTab,
                onTap: (i) => setState(() => _selectedTab = i),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({
    required this.data,
    required this.hasUnread,
    required this.onNotificationTap,
  });

  final ActivitySnapshot data;
  final bool hasUnread;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HeaderWidget(
            userName: data.userName,
            dateLabel: data.dateLabel,
            hasUnread: hasUnread,
            onNotificationTap: onNotificationTap,
          ),
          const SizedBox(height: 22),
          CircularStepIndicator(
            steps: data.todaySteps,
            goal: data.dailyGoal,
            streakDays: data.streakDays,
          ),
          const SizedBox(height: 16),
          MetricCardsRow(
            caloriesKcal: data.caloriesKcal,
            distanceKm: data.distanceKm,
            activeMinutes: data.activeMinutes,
          ),
          const SizedBox(height: 16),
          WeeklyChartWidget(stats: data.weeklyStats),
        ],
      ),
    );
  }
}

class _TrendsTab extends StatelessWidget {
  const _TrendsTab({required this.data});

  final ActivitySnapshot data;

  @override
  Widget build(BuildContext context) {
    final totalWeek = data.weeklyStats.fold(0, (a, b) => a + b.steps);
    final avgWeek = (totalWeek / data.weeklyStats.length).round();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Activity Trends',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Weekly average: ${formatWithCommas(avgWeek)} steps / day',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          WeeklyChartWidget(stats: data.weeklyStats),
          const SizedBox(height: 16),
          Container(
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
                Text(
                  '7-Day Total',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  '${formatWithCommas(totalWeek)} steps',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: TrackerColors.emerald,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Up 12% compared to last week',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChallengesTab extends StatelessWidget {
  const _ChallengesTab();

  @override
  Widget build(BuildContext context) {
    const challenges = [
      ('Weekend Warrior', 'Walk 25,000 steps across Sat & Sun', 0.84),
      ('7-Day Consistency', 'Maintain your daily goal streak', 1.0),
      ('Morning Pace', 'Hit 3,000 steps before 9:00 AM', 0.62),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Challenges', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text(
            'Stay motivated with active weekly milestones.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          ...challenges.map((c) {
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(18),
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
                      Text(
                        c.$1,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      Text(
                        '${(c.$3 * 100).round()}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: TrackerColors.cyan,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(c.$2, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: c.$3,
                      minHeight: 8,
                      backgroundColor: TrackerColors.background,
                      valueColor: const AlwaysStoppedAnimation(
                        TrackerColors.emerald,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.data});

  final ActivitySnapshot data;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profile', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: TrackerColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: TrackerColors.surfaceBorder.withValues(alpha: 0.55),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    gradient: TrackerColors.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'A',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: TrackerColors.background,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.userName,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Daily Goal: ${formatWithCommas(data.dailyGoal)} steps',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
