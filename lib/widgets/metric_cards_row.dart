import 'package:material_ui/material_ui.dart';

import '../theme/tracker_theme.dart';

class MetricCardsRow extends StatelessWidget {
  const MetricCardsRow({
    super.key,
    required this.caloriesKcal,
    required this.distanceKm,
    required this.activeMinutes,
  });

  final int caloriesKcal;
  final double distanceKm;
  final int activeMinutes;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MetricCard(
            icon: Icons.local_fire_department_rounded,
            iconColor: TrackerColors.amber,
            value: '$caloriesKcal',
            unit: 'kcal',
            label: 'Calories',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _MetricCard(
            icon: Icons.location_on_rounded,
            iconColor: TrackerColors.cyan,
            value: distanceKm.toStringAsFixed(1),
            unit: 'km',
            label: 'Distance',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _MetricCard(
            icon: Icons.timer_rounded,
            iconColor: TrackerColors.emerald,
            value: '$activeMinutes',
            unit: 'min',
            label: 'Active',
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.unit,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String unit;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: TrackerColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: TrackerColors.surfaceBorder.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: TrackerColors.textPrimary,
                  letterSpacing: -0.4,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 3),
              Text(
                unit,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
