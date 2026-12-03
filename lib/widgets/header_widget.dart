import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tracker_theme.dart';

class HeaderWidget extends StatelessWidget {
  const HeaderWidget({
    super.key,
    required this.userName,
    required this.dateLabel,
    required this.onNotificationTap,
    this.hasUnread = true,
  });

  final String userName;
  final String dateLabel;
  final VoidCallback onNotificationTap;
  final bool hasUnread;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 13,
                    color: TrackerColors.cyan,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    dateLabel.toUpperCase(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.0,
                      color: TrackerColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Good Evening, $userName! \u{1F45F}',
                style: theme.textTheme.headlineMedium,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            onNotificationTap();
          },
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: TrackerColors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: TrackerColors.surfaceBorder.withValues(alpha: 0.7),
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  color: TrackerColors.textPrimary,
                  size: 24,
                ),
                if (hasUnread)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: TrackerColors.emerald,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: TrackerColors.surface,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
