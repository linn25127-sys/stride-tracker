import 'dart:async';

import 'package:flutter/services.dart';

class WalklyPermissions {
  const WalklyPermissions({
    required this.physicalActivity,
    required this.batteryUnrestricted,
    required this.hasHardwareSensor,
  });

  final bool physicalActivity;
  final bool batteryUnrestricted;
  final bool hasHardwareSensor;
}

class WalklyNativeService {
  WalklyNativeService._();
  static final WalklyNativeService instance = WalklyNativeService._();

  static const MethodChannel _channel = MethodChannel('walkly/native');
  static const EventChannel _stream = EventChannel('walkly/step_stream');

  Future<WalklyPermissions> getPermissions() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'getPermissions',
      );
      return WalklyPermissions(
        physicalActivity: raw?['physicalActivity'] == true,
        batteryUnrestricted: raw?['batteryUnrestricted'] == true,
        hasHardwareSensor: raw?['hasHardwareSensor'] == true,
      );
    } catch (_) {
      return const WalklyPermissions(
        physicalActivity: false,
        batteryUnrestricted: false,
        hasHardwareSensor: false,
      );
    }
  }

  Future<bool> requestPhysicalActivity() async {
    try {
      return await _channel.invokeMethod<bool>('requestPhysicalActivity') ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestBatteryUnrestricted() async {
    try {
      return await _channel.invokeMethod<bool>('requestBatteryUnrestricted') ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveStateJson(String json) async {
    try {
      await _channel.invokeMethod<bool>('saveState', {'json': json});
    } catch (_) {}
  }

  Future<String?> loadStateJson() async {
    try {
      return await _channel.invokeMethod<String>('loadState');
    } catch (_) {
      return null;
    }
  }

  Stream<int> stepIncrements() {
    return _stream
        .receiveBroadcastStream()
        .map((e) => (e is int) ? e : int.tryParse('$e') ?? 0)
        .where((v) => v > 0);
  }
}
