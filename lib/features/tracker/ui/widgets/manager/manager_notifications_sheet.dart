import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

/// Bottom sheet listing supervisor notifications.
class ManagerNotificationsSheet extends StatelessWidget {
  const ManagerNotificationsSheet({super.key, required this.notifications});

  final List<AppNotification> notifications;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      shrinkWrap: true,
      children: [
        Text(
          l10n.notificationsSheet,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 18,
            color: TrackerColors.text,
          ),
        ),
        if (notifications.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text(l10n.noAlerts)),
          ),
        for (final notification in notifications)
          ListTile(
            leading: Icon(
              notification.approvalId == null
                  ? Icons.campaign_outlined
                  : Icons.inbox_outlined,
              color: TrackerColors.primary,
            ),
            title: Text(
              notification.titleOf(l10n.isAr),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '${notification.bodyOf(l10n.isAr)}\n${AppFormat.dateTime(notification.at)}',
              style: TextStyle(color: TrackerColors.textMuted),
            ),
            isThreeLine: true,
          ),
      ],
    );
  }
}
