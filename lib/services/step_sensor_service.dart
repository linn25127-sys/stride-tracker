import 'dart:async';

import 'package:flutter/services.dart';

class StepSensorStatus {
  const StepSensorStatus({
    required this.hasHardware,
    required this.hasPermission,
    required this.sensorType,
  });

  final bool hasHardware;
  final bool hasPermission;
  final String sensorType;
}

class StepSensorService {
  StepSensorService._();
  static final StepSensorService instance = StepSensorService._();

  static const MethodChannel _control = MethodChannel('stride/step_control');
  static const EventChannel _stream = EventChannel('stride/step_stream');

  Future<StepSensorStatus> getStatus() async {
    try {
      final raw = await _control.invokeMapMethod<String, dynamic>('getStatus');
      return StepSensorStatus(
        hasHardware: raw?['hasHardware'] == true,
        hasPermission: raw?['hasPermission'] == true,
        sensorType: (raw?['sensorType'] as String?) ?? 'NONE',
      );
    } catch (_) {
      return const StepSensorStatus(
        hasHardware: false,
        hasPermission: false,
        sensorType: 'SIMULATED',
      );
    }
  }

  Future<bool> requestPermission() async {
    try {
      return await _control.invokeMethod<bool>('requestPermission') ?? false;
    } catch (_) {
      return false;
    }
  }

  Stream<int> stepIncrements() {
    return _stream
        .receiveBroadcastStream()
        .map((e) => (e is int) ? e : int.tryParse('$e') ?? 0)
        .where((v) => v > 0);
  }
}
