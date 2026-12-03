class DailyStepStat {
  const DailyStepStat({
    required this.day,
    required this.steps,
    required this.goal,
  });

  final String day;
  final int steps;
  final int goal;

  bool get hitTarget => steps >= goal;
  double get ratio => (steps / goal).clamp(0.0, 1.2);
}

class ActivitySnapshot {
  const ActivitySnapshot({
    required this.userName,
    required this.dateLabel,
    required this.todaySteps,
    required this.dailyGoal,
    required this.streakDays,
    required this.caloriesKcal,
    required this.distanceKm,
    required this.activeMinutes,
    required this.weeklyStats,
  });

  final String userName;
  final String dateLabel;
  final int todaySteps;
  final int dailyGoal;
  final int streakDays;
  final int caloriesKcal;
  final double distanceKm;
  final int activeMinutes;
  final List<DailyStepStat> weeklyStats;

  double get progress => (todaySteps / dailyGoal).clamp(0.0, 1.0);
  int get percentComplete => (progress * 100).round();

  static const ActivitySnapshot sample = ActivitySnapshot(
    userName: 'Alex',
    dateLabel: 'Thursday, Dec 4',
    todaySteps: 8432,
    dailyGoal: 10000,
    streakDays: 7,
    caloriesKcal: 420,
    distanceKm: 6.1,
    activeMinutes: 52,
    weeklyStats: [
      DailyStepStat(day: 'Mon', steps: 10420, goal: 10000),
      DailyStepStat(day: 'Tue', steps: 7850, goal: 10000),
      DailyStepStat(day: 'Wed', steps: 11290, goal: 10000),
      DailyStepStat(day: 'Thu', steps: 10180, goal: 10000),
      DailyStepStat(day: 'Fri', steps: 6940, goal: 10000),
      DailyStepStat(day: 'Sat', steps: 12450, goal: 10000),
      DailyStepStat(day: 'Sun', steps: 8432, goal: 10000),
    ],
  );
}

String formatWithCommas(int number) {
  final str = number.toString();
  final buf = StringBuffer();
  for (var i = 0; i < str.length; i++) {
    final posFromRight = str.length - i;
    if (i > 0 && posFromRight % 3 == 0) {
      buf.write(',');
    }
    buf.write(str[i]);
  }
  return buf.toString();
}
