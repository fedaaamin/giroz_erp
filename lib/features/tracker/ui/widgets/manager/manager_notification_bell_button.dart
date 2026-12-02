import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_notifications_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_notifications_state.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_notifications_sheet.dart';

/// Bell icon + badge. Needs a [TrackerNotificationsCubit] above it.
class ManagerNotificationBellButton extends StatelessWidget {
  const ManagerNotificationBellButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return BlocBuilder<TrackerNotificationsCubit, TrackerNotificationsState>(
      builder: (context, state) {
        return IconButton(
          tooltip: l10n.notifications,
          onPressed: () => _openSheet(context, state.notifications),
          icon: Badge(
            isLabelVisible: state.unreadCount > 0,
            label: Text('${state.unreadCount}'),
            child: const Icon(Icons.notifications_outlined),
          ),
        );
      },
    );
  }

  /// Shows the list as it was, then marks everything read.
  Future<void> _openSheet(
    BuildContext context,
    List<AppNotification> notifications,
  ) async {
    context.read<TrackerNotificationsCubit>().markAllRead();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => ManagerNotificationsSheet(notifications: notifications),
    );
  }
}
