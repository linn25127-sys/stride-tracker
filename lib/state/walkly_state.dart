import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/walkly_native_service.dart';

enum ActivityLevel {
  sedentary('Sedentary', '5,000 steps/day', 5000),
  lightlyActive('Lightly Active', '7,500 steps/day', 7500),
  moderatelyActive('Moderately Active', '10,000 steps/day', 10000),
  veryActive('Very Active', '12,500+ steps/day', 12500);

  const ActivityLevel(this.title, this.subtitle, this.recommendedGoal);
  final String title;
  final String subtitle;
  final int recommendedGoal;
}

class WalklyState extends ChangeNotifier {
  bool _loaded = false;
  bool _onboardingComplete = false;
  int _selectedTab = 0;

  // User Body Profile (from Onboarding)
  int _age = 24;
  int _weightKg = 65;
  int _heightCm = 172;
  ActivityLevel _activityLevel = ActivityLevel.moderatelyActive;

  // Real 0-Start Step, Hydration & Progress State
  int _dailyGoal = 10000;
  int _todaySteps = 0;
  int _streakDays = 0;
  String _lastDateKey = _dateKey(DateTime.now());
  List<int> _hourlySteps = List<int>.filled(24, 0);
  List<int> _weeklySteps = List<int>.filled(7, 0);
  int _selectedReportDay = DateTime.now().weekday - 1; // 0=Mon..6=Sun
  bool _reportMonthly = false;

  // Extra Play Store Pro Features
  int _waterCups = 0;
  final int _waterGoalCups = 8; // 8 cups = 2,000 ml (250 ml each)
  bool _isPaused = false;
  bool _reminderEnabled = true;
  String _goalCelebratedDate = '';
  bool _pendingGoalCelebration = false;
  double _lifetimeKm = 0.0;

  // Native Permissions
  WalklyPermissions _permissions = const WalklyPermissions(
    physicalActivity: false,
    batteryUnrestricted: false,
    notifications: false,
    hasHardwareSensor: false,
    serviceRunning: false,
    isPaused: false,
  );
  StreamSubscription<NativeStepEvent>? _stepSub;

  bool get loaded => _loaded;
  bool get onboardingComplete => _onboardingComplete;
  int get selectedTab => _selectedTab;
  int get age => _age;
  int get weightKg => _weightKg;
  int get heightCm => _heightCm;
  ActivityLevel get activityLevel => _activityLevel;

  int get dailyGoal => _dailyGoal;
  int get todaySteps => _todaySteps;
  int get streakDays => _streakDays;
  List<int> get hourlySteps => List.unmodifiable(_hourlySteps);
  List<int> get weeklySteps => List.unmodifiable(_weeklySteps);
  int get selectedReportDay => _selectedReportDay;
  bool get reportMonthly => _reportMonthly;
  int get waterCups => _waterCups;
  int get waterGoalCups => _waterGoalCups;
  int get waterMl => _waterCups * 250;
  bool get isPaused => _isPaused;
  bool get reminderEnabled => _reminderEnabled;
  bool get pendingGoalCelebration => _pendingGoalCelebration;
  double get lifetimeKm => _lifetimeKm;
  WalklyPermissions get permissions => _permissions;

  // Derived physiological metrics from Age, Weight, Height
  double get strideMeters => (_heightCm * 0.415) / 100.0;
  double get distanceKm => (_todaySteps * strideMeters) / 1000.0;
  int get caloriesKcal => (distanceKm * _weightKg * 0.87).round();
  int get activeMinutes => (_todaySteps / 160).round();
  int get stepsRemaining => (_dailyGoal - _todaySteps).clamp(0, _dailyGoal);
  double get progress =>
      _dailyGoal > 0 ? (_todaySteps / _dailyGoal).clamp(0.0, 1.0) : 0.0;

  double get bmi {
    final hm = _heightCm / 100.0;
    return _weightKg / (hm * hm);
  }

  String get bmiCategory {
    final v = bmi;
    if (v < 18.5) return 'Underweight';
    if (v < 25.0) return 'Healthy';
    if (v < 30.0) return 'Overweight';
    return 'Obese';
  }

  int get totalWeeklySteps => _weeklySteps.fold(0, (a, b) => a + b);
  int get activeDaysThisWeek => _weeklySteps.where((s) => s > 0).length;
  int get dailyAverageSteps => activeDaysThisWeek == 0
      ? 0
      : (totalWeeklySteps / activeDaysThisWeek).round();
  double get totalWeeklyKm => (totalWeeklySteps * strideMeters) / 1000.0;

  static String _dateKey(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  Future<void> initialize() async {
    final saved = await WalklyNativeService.instance.loadStateJson();
    if (saved != null && saved.isNotEmpty) {
      try {
        final map = jsonDecode(saved) as Map<String, dynamic>;
        _onboardingComplete = map['onboarded'] == true;
        _age = (map['age'] as int?) ?? 24;
        _weightKg = (map['weightKg'] as int?) ?? 65;
        _heightCm = (map['heightCm'] as int?) ?? 172;
        final lvlIdx = (map['activityLevel'] as int?) ?? 2;
        _activityLevel = ActivityLevel
            .values[lvlIdx.clamp(0, ActivityLevel.values.length - 1)];
        _dailyGoal = (map['dailyGoal'] as int?) ?? 10000;
        _todaySteps = (map['todaySteps'] as int?) ?? 0;
        _streakDays = (map['streakDays'] as int?) ?? 0;
        _lastDateKey =
            (map['lastDateKey'] as String?) ?? _dateKey(DateTime.now());
        _waterCups = (map['waterCups'] as int?) ?? 0;
        _isPaused = map['isPaused'] == true;
        _reminderEnabled = map['reminderEnabled'] != false;
        _goalCelebratedDate = (map['goalCelebratedDate'] as String?) ?? '';
        _lifetimeKm = (map['lifetimeKm'] as num?)?.toDouble() ?? 0.0;

        final rawHourly = map['hourlySteps'];
        if (rawHourly is List && rawHourly.length == 24) {
          _hourlySteps = rawHourly.map((e) => (e as num).toInt()).toList();
        }
        final rawWeekly = map['weeklySteps'];
        if (rawWeekly is List && rawWeekly.length == 7) {
          _weeklySteps = rawWeekly.map((e) => (e as num).toInt()).toList();
        }
      } catch (_) {}
    }

    _checkMidnightRollover();
    await _mergeBackgroundSteps();
    await refreshPermissions();
    _bindSensor();

    if (_onboardingComplete) {
      await _syncNativeService();
    }

    _loaded = true;
    notifyListeners();
  }

  Future<void> onAppResumed() async {
    _checkMidnightRollover();
    await _mergeBackgroundSteps();
    await refreshPermissions();
    notifyListeners();
  }

  void _checkMidnightRollover() {
    final now = DateTime.now();
    final todayKey = _dateKey(now);
    if (_lastDateKey == todayKey) {
      final todayIdx = now.weekday - 1;
      _weeklySteps[todayIdx] = _todaySteps;
      return;
    }

    // New calendar day detected
    final prevDate = DateTime.tryParse(_lastDateKey);
    final dayDiff = prevDate == null
        ? 1
        : DateTime(now.year, now.month, now.day)
              .difference(DateTime(prevDate.year, prevDate.month, prevDate.day))
              .inDays;

    if (dayDiff == 1 && _todaySteps >= _dailyGoal) {
      _streakDays += 1;
    } else if (dayDiff > 1 || _todaySteps < _dailyGoal) {
      _streakDays = 0;
    }

    // Reset weekly array if we crossed into a new Monday week
    if (dayDiff >= 7 || (prevDate != null && now.weekday < prevDate.weekday)) {
      _weeklySteps = List<int>.filled(7, 0);
    }

    _todaySteps = 0;
    _hourlySteps = List<int>.filled(24, 0);
    _waterCups = 0;
    _lastDateKey = todayKey;
    _selectedReportDay = now.weekday - 1;
    _weeklySteps[now.weekday - 1] = 0;
    _persist();
  }

  Future<void> _mergeBackgroundSteps() async {
    final bgSteps = await WalklyNativeService.instance.consumeBackgroundSteps();
    if (bgSteps > 0) {
      _applySteps(bgSteps);
    }
  }

  Future<void> refreshPermissions() async {
    _permissions = await WalklyNativeService.instance.getPermissions();
    _isPaused = _permissions.isPaused;
    notifyListeners();
  }

  void _bindSensor() {
    _stepSub?.cancel();
    _stepSub = WalklyNativeService.instance.stepEvents().listen((event) {
      var changed = false;
      if (event.paused != _isPaused) {
        _isPaused = event.paused;
        changed = true;
      }
      if (event.delta > 0 && !_isPaused) {
        _applySteps(event.delta);
        changed = true;
      }
      if (changed) {
        _persist();
        notifyListeners();
      }
    });
  }

  void _applySteps(int delta) {
    if (delta <= 0) return;
    _checkMidnightRollover();
    final now = DateTime.now();
    _todaySteps += delta;
    _hourlySteps[now.hour] += delta;
    _weeklySteps[now.weekday - 1] = _todaySteps;
    _lifetimeKm += (delta * strideMeters) / 1000.0;

    final todayKey = _dateKey(now);
    if (_todaySteps >= _dailyGoal && _goalCelebratedDate != todayKey) {
      _goalCelebratedDate = todayKey;
      _pendingGoalCelebration = true;
      if (_streakDays == 0) {
        _streakDays = 1;
      }
    }
  }

  void dismissGoalCelebration() {
    _pendingGoalCelebration = false;
    notifyListeners();
  }

  Future<void> requestPhysicalActivity() async {
    HapticFeedback.lightImpact();
    await WalklyNativeService.instance.requestPhysicalActivity();
    await Future<void>.delayed(const Duration(milliseconds: 600));
    await refreshPermissions();
    await _syncNativeService();
  }

  Future<void> requestBatteryUnrestricted() async {
    HapticFeedback.lightImpact();
    await WalklyNativeService.instance.requestBatteryUnrestricted();
    await Future<void>.delayed(const Duration(milliseconds: 600));
    await refreshPermissions();
  }

  Future<void> requestNotifications() async {
    HapticFeedback.lightImpact();
    await WalklyNativeService.instance.requestNotifications();
    await Future<void>.delayed(const Duration(milliseconds: 600));
    await refreshPermissions();
    await _syncNativeService();
  }

  Future<void> togglePauseTracking() async {
    HapticFeedback.selectionClick();
    _isPaused = !_isPaused;
    _persist();
    notifyListeners();
    await WalklyNativeService.instance.setTrackingPaused(_isPaused);
    await _syncNativeService();
  }

  Future<void> sendWalkReminderNow() async {
    HapticFeedback.lightImpact();
    if (!_permissions.notifications) {
      await requestNotifications();
    }
    await WalklyNativeService.instance.sendWalkReminder(
      steps: _todaySteps,
      goal: _dailyGoal,
    );
  }

  void setReminderEnabled(bool enabled) {
    HapticFeedback.selectionClick();
    _reminderEnabled = enabled;
    _persist();
    notifyListeners();
  }

  void addWaterCup() {
    HapticFeedback.lightImpact();
    if (_waterCups < 16) {
      _waterCups += 1;
      _persist();
      notifyListeners();
    }
  }

  void setWaterCups(int cups) {
    HapticFeedback.selectionClick();
    _waterCups = cups.clamp(0, 16);
    _persist();
    notifyListeners();
  }

  void setAge(int value) {
    _age = value.clamp(10, 99);
    _persist();
    notifyListeners();
  }

  void setWeightKg(int value) {
    _weightKg = value.clamp(30, 180);
    _persist();
    _syncNativeService();
    notifyListeners();
  }

  void setHeightCm(int value) {
    _heightCm = value.clamp(120, 220);
    _persist();
    _syncNativeService();
    notifyListeners();
  }

  void setActivityLevel(ActivityLevel level) {
    HapticFeedback.selectionClick();
    _activityLevel = level;
    _dailyGoal = level.recommendedGoal;
    _persist();
    _syncNativeService();
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    HapticFeedback.mediumImpact();
    _onboardingComplete = true;
    _persist();
    notifyListeners();
    await _syncNativeService();
  }

  void reopenOnboarding() {
    HapticFeedback.selectionClick();
    _onboardingComplete = false;
    notifyListeners();
  }

  void setTab(int idx) {
    if (_selectedTab == idx) return;
    HapticFeedback.selectionClick();
    _selectedTab = idx;
    notifyListeners();
  }

  void setDailyGoal(int goal) {
    _dailyGoal = goal.clamp(2000, 25000);
    _persist();
    _syncNativeService();
    notifyListeners();
  }

  void setSelectedReportDay(int idx) {
    HapticFeedback.selectionClick();
    _selectedReportDay = idx.clamp(0, 6);
    notifyListeners();
  }

  void setReportMonthly(bool monthly) {
    HapticFeedback.selectionClick();
    _reportMonthly = monthly;
    notifyListeners();
  }

  Future<void> resetTodaySteps() async {
    HapticFeedback.mediumImpact();
    _todaySteps = 0;
    _hourlySteps = List<int>.filled(24, 0);
    _weeklySteps[DateTime.now().weekday - 1] = 0;
    _goalCelebratedDate = '';
    _pendingGoalCelebration = false;
    _persist();
    notifyListeners();
    await _syncNativeService();
  }

  Future<void> _syncNativeService() async {
    await WalklyNativeService.instance.startOrSyncTrackingService(
      steps: _todaySteps,
      goal: _dailyGoal,
      weightKg: _weightKg,
      heightCm: _heightCm,
      paused: _isPaused,
    );
  }

  void _persist() {
    final json = jsonEncode({
      'onboarded': _onboardingComplete,
      'age': _age,
      'weightKg': _weightKg,
      'heightCm': _heightCm,
      'activityLevel': _activityLevel.index,
      'dailyGoal': _dailyGoal,
      'todaySteps': _todaySteps,
      'streakDays': _streakDays,
      'lastDateKey': _lastDateKey,
      'hourlySteps': _hourlySteps,
      'weeklySteps': _weeklySteps,
      'waterCups': _waterCups,
      'isPaused': _isPaused,
      'reminderEnabled': _reminderEnabled,
      'goalCelebratedDate': _goalCelebratedDate,
      'lifetimeKm': _lifetimeKm,
    });
    WalklyNativeService.instance.saveStateJson(json);
  }

  @override
  void dispose() {
    _stepSub?.cancel();
    super.dispose();
  }
}

String fmtNum(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}
