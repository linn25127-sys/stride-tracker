import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/step_sensor_service.dart';

class DayActivity {
  const DayActivity({
    required this.letter,
    required this.label,
    required this.steps,
  });

  final String letter;
  final String label;
  final int steps;
}

class StrideState extends ChangeNotifier {
  int _selectedTab = 0;
  int _dailyGoal = 10000;
  int _todaySteps = 8420;
  int _strideCm = 74;
  int _weightKg = 66;
  int _cadenceSpm = 114;

  // Hardware sensor status
  StepSensorStatus _sensorStatus = const StepSensorStatus(
    hasHardware: false,
    hasPermission: false,
    sensorType: 'INITIALIZING',
  );
  StreamSubscription<int>? _stepSub;

  // Live walk session
  bool _walkRunning = false;
  int _walkSeconds = 1458; // 24:18 initial showcase
  int _walkSteps = 3120;
  Timer? _walkTimer;

  // 7-day weekly data (Mon-Sun)
  final List<int> _weeklySteps = [7900, 10200, 8100, 9600, 11400, 12830, 8420];
  int _selectedChartIndex = 5; // Sat highlighted

  int get selectedTab => _selectedTab;
  int get dailyGoal => _dailyGoal;
  int get todaySteps => _todaySteps;
  int get strideCm => _strideCm;
  int get weightKg => _weightKg;
  int get cadenceSpm => _cadenceSpm;
  StepSensorStatus get sensorStatus => _sensorStatus;

  bool get walkRunning => _walkRunning;
  int get walkSeconds => _walkSeconds;
  int get walkSteps => _walkSteps;
  int get selectedChartIndex => _selectedChartIndex;

  double get todayProgress => (_todaySteps / _dailyGoal).clamp(0.0, 1.0);
  int get todayPercent => ((_todaySteps / _dailyGoal) * 100).round();
  int get caloriesKcal => (_todaySteps * 0.0456).round();
  double get distanceKm => (_todaySteps * _strideCm) / 100000.0;
  int get activeMinutes => (_todaySteps / 156).round();

  int get totalWeeklySteps => _weeklySteps.fold(0, (a, b) => a + b);

  List<DayActivity> get weekDays {
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return List.generate(7, (i) {
      return DayActivity(
        letter: letters[i],
        label: labels[i],
        steps: i == 6 ? _todaySteps : _weeklySteps[i],
      );
    });
  }

  String get walkPaceLabel {
    final km = (_walkSteps * _strideCm) / 100000.0;
    if (km < 0.05 || _walkSeconds < 10) return '0:00';
    final secPerKm = (_walkSeconds / km).round();
    final m = secPerKm ~/ 60;
    final s = secPerKm % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  Future<void> initSensor() async {
    _sensorStatus = await StepSensorService.instance.getStatus();
    if (_sensorStatus.hasHardware && _sensorStatus.hasPermission) {
      _bindStepStream();
    }
    notifyListeners();
  }

  Future<void> requestSensorPermission() async {
    HapticFeedback.lightImpact();
    await StepSensorService.instance.requestPermission();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    _sensorStatus = await StepSensorService.instance.getStatus();
    if (_sensorStatus.hasHardware && _sensorStatus.hasPermission) {
      _bindStepStream();
    }
    notifyListeners();
  }

  void _bindStepStream() {
    _stepSub?.cancel();
    _stepSub = StepSensorService.instance.stepIncrements().listen((inc) {
      addSteps(inc);
    });
  }

  void addSteps(int delta) {
    if (delta <= 0) return;
    _todaySteps += delta;
    _weeklySteps[6] = _todaySteps;
    if (_walkRunning) {
      _walkSteps += delta;
    }
    notifyListeners();
  }

  void setTab(int index) {
    if (_selectedTab == index) return;
    HapticFeedback.selectionClick();
    _selectedTab = index;
    notifyListeners();
  }

  void setSelectedChartIndex(int index) {
    HapticFeedback.selectionClick();
    _selectedChartIndex = index.clamp(0, 6);
    notifyListeners();
  }

  void setDailyGoal(int goal) {
    _dailyGoal = goal.clamp(4000, 20000);
    notifyListeners();
  }

  void setStrideCm(int cm) {
    _strideCm = cm.clamp(50, 110);
    notifyListeners();
  }

  void setWeightKg(int kg) {
    _weightKg = kg.clamp(35, 150);
    notifyListeners();
  }

  void toggleWalkSession() {
    HapticFeedback.mediumImpact();
    _walkRunning = !_walkRunning;
    if (_walkRunning) {
      _walkTimer?.cancel();
      _walkTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        _walkSeconds++;
        notifyListeners();
      });
    } else {
      _walkTimer?.cancel();
    }
    notifyListeners();
  }

  void resetWalkSession() {
    HapticFeedback.lightImpact();
    _walkTimer?.cancel();
    _walkRunning = false;
    _walkSeconds = 0;
    _walkSteps = 0;
    notifyListeners();
  }

  void simulateWalkBurst() {
    HapticFeedback.selectionClick();
    _todaySteps += 35;
    _weeklySteps[6] = _todaySteps;
    _walkSteps += 35;
    _walkSeconds += 18;
    _cadenceSpm = 112 + (_todaySteps % 9);
    notifyListeners();
  }

  @override
  void dispose() {
    _stepSub?.cancel();
    _walkTimer?.cancel();
    super.dispose();
  }
}

String formatSteps(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final fromRight = s.length - i;
    if (i > 0 && fromRight % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return buf.toString();
}
