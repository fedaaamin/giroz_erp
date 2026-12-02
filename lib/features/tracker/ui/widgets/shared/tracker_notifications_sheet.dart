import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_notifications_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_notifications_state.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

/// Bottom sheet listing tracker notifications; marks them read on open.
class TrackerNotificationsSheet extends StatelessWidget {
  const TrackerNotificationsSheet({super.key});

  static Future<void> show(BuildContext context) {
    final cubit = context.read<TrackerNotificationsCubit>();
    cubit.markAllRead();
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const TrackerNotificationsSheet(),
      ),
    );
  }

  IconData _iconFor(AppNotification item) {
    final title = item.title.toLowerCase();
    if (title.contains('مسار') ||
        title.contains('itinerary') ||
        title.contains('route')) {
      return Icons.route;
    }
    if (title.contains('مهمة') || title.contains('task')) {
      return Icons.assignment_turned_in_outlined;
    }
    return Icons.campaign_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return BlocBuilder<TrackerNotificationsCubit, TrackerNotificationsState>(
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.notificationsSheet,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            if (state.notifications.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.noAlerts),
              ),
            for (final item in state.notifications)
              ListTile(
                leading: Icon(_iconFor(item), color: TrackerColors.primary),
                title: Text(
                  item.titleOf(l10n.isAr),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: TrackerColors.text,
                  ),
                ),
                subtitle: Text(
                  '${item.bodyOf(l10n.isAr)}\n${AppFormat.dateTime(item.at)}',
                  style: TextStyle(color: TrackerColors.textMuted),
                ),
                isThreeLine: true,
              ),
          ],
        );
      },
    );
  }
}
