import 'package:material_ui/material_ui.dart';

import '../state/stride_state.dart';
import '../theme/stride_theme.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key, required this.state});

  final StrideState state;

  @override
  Widget build(BuildContext context) {
    final sensor = state.sensorStatus;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Goals & Sensor',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              letterSpacing: -1.0,
              color: StrideColors.white,
            ),
          ),
          const SizedBox(height: 20),

          // Daily Goal Adjuster Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: StrideColors.graphite,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: StrideColors.hairline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Daily Step Target',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: StrideColors.white,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      formatSteps(state.dailyGoal),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: StrideColors.volt,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Slider(
                  min: 4000,
                  max: 20000,
                  divisions: 32,
                  value: state.dailyGoal.toDouble(),
                  activeColor: StrideColors.volt,
                  inactiveColor: StrideColors.graphiteLight,
                  onChanged: (v) => state.setDailyGoal(v.round()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Hardware Step Sensor Status Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: StrideColors.graphite,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: StrideColors.hairline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.sensors_rounded,
                      color: StrideColors.volt,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Hardware Step Sensor',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: StrideColors.white,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      sensor.hasPermission ? 'ACTIVE' : 'PERMISSION',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: sensor.hasPermission
                            ? StrideColors.volt
                            : StrideColors.inkMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Sensor: ${sensor.sensorType}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: StrideColors.inkMuted,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: StrideColors.volt,
                          foregroundColor: StrideColors.inkOnVolt,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: state.requestSensorPermission,
                        child: const Text(
                          'Enable Sensor',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: StrideColors.white,
                        side: const BorderSide(color: StrideColors.hairline),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: state.simulateWalkBurst,
                      child: const Text('+35 Steps'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Body Calibration Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: StrideColors.graphite,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: StrideColors.hairline),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text(
                      'Stride Length',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: StrideColors.white,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${state.strideCm} cm',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: StrideColors.volt,
                      ),
                    ),
                  ],
                ),
                Slider(
                  min: 55,
                  max: 100,
                  value: state.strideCm.toDouble(),
                  activeColor: StrideColors.volt,
                  inactiveColor: StrideColors.graphiteLight,
                  onChanged: (v) => state.setStrideCm(v.round()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
