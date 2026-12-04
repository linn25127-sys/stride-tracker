import 'dart:async';

import 'package:flutter/services.dart';

class WalklyPermissions {
  const WalklyPermissions({
    required this.physicalActivity,
    required this.batteryUnrestricted,
    required this.notifications,
    required this.hasHardwareSensor,
    required this.serviceRunning,
    required this.isPaused,
  });

  final bool physicalActivity;
  final bool batteryUnrestricted;
  final bool notifications;
  final bool hasHardwareSensor;
  final bool serviceRunning;
  final bool isPaused;
}

class NativeStepEvent {
  const NativeStepEvent({required this.delta, required this.paused});

  final int delta;
  final bool paused;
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
        notifications: raw?['notifications'] == true,
        hasHardwareSensor: raw?['hasHardwareSensor'] == true,
        serviceRunning: raw?['serviceRunning'] == true,
        isPaused: raw?['isPaused'] == true,
      );
    } catch (_) {
      return const WalklyPermissions(
        physicalActivity: false,
        batteryUnrestricted: false,
        notifications: false,
        hasHardwareSensor: false,
        serviceRunning: false,
        isPaused: false,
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

  Future<bool> requestNotifications() async {
    try {
      return await _channel.invokeMethod<bool>('requestNotifications') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> startOrSyncTrackingService({
    required int steps,
    required int goal,
    required int weightKg,
    required int heightCm,
    required bool paused,
  }) async {
    try {
      await _channel.invokeMethod<bool>('startTrackingService', {
        'steps': steps,
        'goal': goal,
        'weightKg': weightKg,
        'heightCm': heightCm,
        'paused': paused,
      });
    } catch (_) {}
  }

  Future<void> setTrackingPaused(bool paused) async {
    try {
      await _channel.invokeMethod<bool>('setTrackingPaused', {
        'paused': paused,
      });
    } catch (_) {}
  }

  Future<void> sendWalkReminder({required int steps, required int goal}) async {
    try {
      await _channel.invokeMethod<bool>('sendWalkReminder', {
        'steps': steps,
        'goal': goal,
      });
    } catch (_) {}
  }

  Future<int> consumeBackgroundSteps() async {
    try {
      return await _channel.invokeMethod<int>('consumeBackgroundSteps') ?? 0;
    } catch (_) {
      return 0;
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

  Future<void> exitApp() async {
    try {
      await _channel.invokeMethod<bool>('exitApp');
    } catch (_) {
      await SystemNavigator.pop();
    }
  }

  Stream<NativeStepEvent> stepEvents() {
    return _stream.receiveBroadcastStream().map((raw) {
      if (raw is Map) {
        final d = raw['delta'];
        final p = raw['paused'];
        return NativeStepEvent(
          delta: (d is int) ? d : int.tryParse('$d') ?? 0,
          paused: p == true,
        );
      }
      if (raw is int) {
        return NativeStepEvent(delta: raw, paused: false);
      }
      return const NativeStepEvent(delta: 0, paused: false);
    });
  }
}
