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

  // Step & Progress State
  int _dailyGoal = 10000;
  int _todaySteps = 8420;
  int _streakDays = 7;
  final List<int> _weeklySteps = [7950, 9620, 7480, 9240, 8110, 11420, 8420];
  int _selectedReportDay = 5; // Sat
  bool _reportMonthly = false;

  // Native Permissions
  WalklyPermissions _permissions = const WalklyPermissions(
    physicalActivity: false,
    batteryUnrestricted: false,
    hasHardwareSensor: false,
  );
  StreamSubscription<int>? _stepSub;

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
  List<int> get weeklySteps => List.unmodifiable(_weeklySteps);
  int get selectedReportDay => _selectedReportDay;
  bool get reportMonthly => _reportMonthly;
  WalklyPermissions get permissions => _permissions;

  // Derived physiological metrics from Age, Weight, Height
  double get strideMeters => (_heightCm * 0.415) / 100.0;
  double get distanceKm => (_todaySteps * strideMeters) / 1000.0;
  int get caloriesKcal => (distanceKm * _weightKg * 0.87).round();
  int get activeMinutes => (_todaySteps / 160).round();
  int get stepsRemaining => (_dailyGoal - _todaySteps).clamp(0, _dailyGoal);
  double get progress => (_todaySteps / _dailyGoal).clamp(0.0, 1.0);
  double get bmi {
    final hm = _heightCm / 100.0;
    return _weightKg / (hm * hm);
  }

  int get totalWeeklySteps => _weeklySteps.fold(0, (a, b) => a + b);
  int get dailyAverageSteps => (totalWeeklySteps / 7).round();
  double get totalWeeklyKm => (totalWeeklySteps * strideMeters) / 1000.0;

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
        _todaySteps = (map['todaySteps'] as int?) ?? 8420;
        _weeklySteps[6] = _todaySteps;
      } catch (_) {}
    }

    await refreshPermissions();
    _loaded = true;
    notifyListeners();
  }

  Future<void> refreshPermissions() async {
    _permissions = await WalklyNativeService.instance.getPermissions();
    if (_permissions.physicalActivity && _permissions.hasHardwareSensor) {
      _bindSensor();
    }
    notifyListeners();
  }

  void _bindSensor() {
    _stepSub?.cancel();
    _stepSub = WalklyNativeService.instance.stepIncrements().listen((delta) {
      addSteps(delta);
    });
  }

  Future<void> requestPhysicalActivity() async {
    HapticFeedback.lightImpact();
    await WalklyNativeService.instance.requestPhysicalActivity();
    await Future<void>.delayed(const Duration(milliseconds: 600));
    await refreshPermissions();
  }

  Future<void> requestBatteryUnrestricted() async {
    HapticFeedback.lightImpact();
    await WalklyNativeService.instance.requestBatteryUnrestricted();
    await Future<void>.delayed(const Duration(milliseconds: 600));
    await refreshPermissions();
  }

  void setAge(int value) {
    _age = value.clamp(10, 99);
    _persist();
    notifyListeners();
  }

  void setWeightKg(int value) {
    _weightKg = value.clamp(30, 180);
    _persist();
    notifyListeners();
  }

  void setHeightCm(int value) {
    _heightCm = value.clamp(120, 220);
    _persist();
    notifyListeners();
  }

  void setActivityLevel(ActivityLevel level) {
    HapticFeedback.selectionClick();
    _activityLevel = level;
    _dailyGoal = level.recommendedGoal;
    _persist();
    notifyListeners();
  }

  void completeOnboarding() {
    HapticFeedback.mediumImpact();
    _onboardingComplete = true;
    _persist();
    notifyListeners();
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

  void addSteps(int delta) {
    if (delta <= 0) return;
    _todaySteps += delta;
    _weeklySteps[6] = _todaySteps;
    _persist();
    notifyListeners();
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
