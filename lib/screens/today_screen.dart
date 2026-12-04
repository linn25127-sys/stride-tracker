import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../state/walkly_state.dart';
import '../theme/walkly_theme.dart';
import '../widgets/horseshoe_step_arc.dart';
import '../widgets/walkly_dialogs.dart';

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

    // Real hourly steps for 08:00..18:00 (11 slots)
    final slotHours = List<int>.generate(11, (i) => 8 + i);
    final slotSteps = slotHours.map((h) => state.hourlySteps[h]).toList();
    final maxHour = slotSteps.fold<int>(0, math.max);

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
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  onPressed: () => showNotificationSheet(context, state),
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: WalklyColors.ink,
                  ),
                ),
                if (state.permissions.notifications)
                  Positioned(
                    right: 11,
                    top: 11,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: WalklyColors.coral,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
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

        // Hero Horseshoe Step Arc Card (0-start, zero overlap, custom sneaker, Tracking/Pause pill)
        HorseshoeStepArc(
          steps: state.todaySteps,
          goal: state.dailyGoal,
          streakDays: state.streakDays,
          isPaused: state.isPaused,
          onTogglePause: state.togglePauseTracking,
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

        // Water Intake Hydration Tracker Card (matching preview right phone)
        _WaterIntakeCard(state: state),
        const SizedBox(height: 14),

        // BMI Health Range Gauge Card (matching preview right phone)
        _BmiHealthCard(state: state),
        const SizedBox(height: 14),

        // Real Active Hours Card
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
                  Text(
                    state.todaySteps == 0
                        ? 'Ready to walk'
                        : '${fmtNum(state.todaySteps)} today',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: WalklyColors.inkMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 70,
                child: Row(
                  children: List.generate(slotSteps.length, (i) {
                    final s = slotSteps[i];
                    final ratio = (maxHour > 0 && s > 0)
                        ? (s / maxHour).clamp(0.14, 1.0)
                        : 0.0;
                    final isCurrentHour = slotHours[i] == DateTime.now().hour;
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
                          child: ratio > 0
                              ? FractionallySizedBox(
                                  heightFactor: ratio,
                                  widthFactor: 1.0,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 350),
                                    curve: Curves.easeOutCubic,
                                    decoration: BoxDecoration(
                                      color: isCurrentHour
                                          ? WalklyColors.mint
                                          : WalklyColors.coral,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                )
                              : null,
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

class _WaterIntakeCard extends StatelessWidget {
  const _WaterIntakeCard({required this.state});

  final WalklyState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: walklyCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Water Intake', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${state.waterCups} / ${state.waterGoalCups} cups • ${fmtNum(state.waterMl)} ml',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: state.addWaterCup,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: WalklyColors.blue,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: WalklyColors.blue.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Text(
                    '+250 ml',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(state.waterGoalCups, (i) {
              final filled = i < state.waterCups;
              return GestureDetector(
                onTap: () {
                  if (filled && i == state.waterCups - 1) {
                    state.setWaterCups(i);
                  } else {
                    state.setWaterCups(i + 1);
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 32,
                  height: 36,
                  decoration: BoxDecoration(
                    color: filled
                        ? WalklyColors.blueSoft
                        : WalklyColors.surfaceSoft,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    filled
                        ? Icons.water_drop_rounded
                        : Icons.water_drop_outlined,
                    size: 19,
                    color: filled ? WalklyColors.blue : WalklyColors.inkMuted,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _BmiHealthCard extends StatelessWidget {
  const _BmiHealthCard({required this.state});

  final WalklyState state;

  Color _statusColor(String cat) {
    switch (cat) {
      case 'Underweight':
        return WalklyColors.blue;
      case 'Healthy':
        return WalklyColors.mint;
      case 'Overweight':
        return WalklyColors.amber;
      default:
        return WalklyColors.coral;
    }
  }

  Color _statusBg(String cat) {
    switch (cat) {
      case 'Underweight':
        return WalklyColors.blueSoft;
      case 'Healthy':
        return WalklyColors.mintSoft;
      case 'Overweight':
        return WalklyColors.amberSoft;
      default:
        return WalklyColors.coralSoft;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bmiVal = state.bmi;
    final cat = state.bmiCategory;
    final statusColor = _statusColor(cat);
    // Map BMI 15..35 onto 0.0..1.0
    final normalized = ((bmiVal - 15.0) / 20.0).clamp(0.04, 0.96);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: walklyCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('BMI Health', style: theme.textTheme.titleMedium),
              const Spacer(),
              Text(
                bmiVal.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: WalklyColors.ink,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _statusBg(cat),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  cat,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final thumbX = (normalized * w).clamp(9.0, w - 9.0);
              return SizedBox(
                height: 22,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: SizedBox(
                        height: 9,
                        child: Row(
                          children: [
                            Expanded(
                              flex: 18,
                              child: Container(color: WalklyColors.blue),
                            ),
                            const SizedBox(width: 2),
                            Expanded(
                              flex: 32,
                              child: Container(color: WalklyColors.mint),
                            ),
                            const SizedBox(width: 2),
                            Expanded(
                              flex: 25,
                              child: Container(color: WalklyColors.amber),
                            ),
                            const SizedBox(width: 2),
                            Expanded(
                              flex: 25,
                              child: Container(color: WalklyColors.coral),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: thumbX - 9,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: statusColor, width: 3.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.16),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 6),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '18.5',
                style: TextStyle(fontSize: 11, color: WalklyColors.inkMuted),
              ),
              Text(
                '25.0',
                style: TextStyle(fontSize: 11, color: WalklyColors.inkMuted),
              ),
              Text(
                '30.0',
                style: TextStyle(fontSize: 11, color: WalklyColors.inkMuted),
              ),
            ],
          ),
        ],
      ),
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
