import 'package:material_ui/material_ui.dart';

import '../state/walkly_state.dart';
import '../theme/walkly_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.state});

  final WalklyState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final perms = state.permissions;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: [
        Text('Me', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 18),

        // Body Profile Summary Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: walklyCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Body Profile', style: theme.textTheme.titleMedium),
                  const Spacer(),
                  TextButton(
                    onPressed: state.reopenOnboarding,
                    child: const Text('Edit'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _InfoRow(label: 'Age', value: '${state.age} yrs'),
              _InfoRow(label: 'Weight', value: '${state.weightKg} kg'),
              _InfoRow(label: 'Height', value: '${state.heightCm} cm'),
              _InfoRow(
                label: 'BMI',
                value: '${state.bmi.toStringAsFixed(1)} (${state.bmiCategory})',
              ),
              _InfoRow(
                label: 'Stride Length',
                value: '${(state.strideMeters * 100).round()} cm',
              ),
              _InfoRow(
                label: 'Activity Level',
                value: state.activityLevel.title,
                isLast: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Tracking Permissions Card (all 3 real Android permissions)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: walklyCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tracking Permissions', style: theme.textTheme.titleMedium),
              const SizedBox(height: 14),
              _PermRow(
                title: 'Physical Activity',
                granted: perms.physicalActivity,
                onGrant: state.requestPhysicalActivity,
              ),
              const Divider(height: 22),
              _PermRow(
                title: 'Battery: No Restrictions',
                granted: perms.batteryUnrestricted,
                onGrant: state.requestBatteryUnrestricted,
              ),
              const Divider(height: 22),
              _PermRow(
                title: 'Live Notifications',
                granted: perms.notifications,
                onGrant: state.requestNotifications,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Sensor & Controls Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: walklyCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Step Sensor & Controls',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              _InfoRow(
                label: 'Hardware Pedometer',
                value: perms.hasHardwareSensor ? 'Detected' : 'Not Detected',
              ),
              _InfoRow(
                label: 'Background Service',
                value: state.isPaused
                    ? 'Paused'
                    : (perms.serviceRunning ? 'Active' : 'Ready'),
                isLast: true,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: WalklyColors.coralSoft,
                        foregroundColor: WalklyColors.coral,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () async {
                        await state.sendWalkReminderNow();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: WalklyColors.ink,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              content: const Text(
                                'Walk Reminder notification sent!',
                              ),
                            ),
                          );
                        }
                      },
                      child: const Text(
                        'Test Reminder',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: WalklyColors.surfaceSoft,
                        foregroundColor: WalklyColors.ink,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () async {
                        await state.resetTodaySteps();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: WalklyColors.ink,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              content: const Text("Today's steps reset to 0"),
                            ),
                          );
                        }
                      },
                      child: const Text(
                        'Reset Today',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: WalklyColors.hairline)),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: WalklyColors.inkMuted),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: WalklyColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _PermRow extends StatelessWidget {
  const _PermRow({
    required this.title,
    required this.granted,
    required this.onGrant,
  });

  final String title;
  final bool granted;
  final VoidCallback onGrant;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: WalklyColors.ink,
            ),
          ),
        ),
        granted
            ? Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: WalklyColors.mintSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'Allowed',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: WalklyColors.mint,
                  ),
                ),
              )
            : GestureDetector(
                onTap: onGrant,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: WalklyColors.coral,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Allow',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
      ],
    );
  }
}
