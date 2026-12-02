import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_notifications_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_notifications_state.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_notifications_sheet.dart';

/// Bell icon with unread badge; opens the notifications sheet.
class TrackerNotificationBell extends StatelessWidget {
  const TrackerNotificationBell({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return BlocBuilder<TrackerNotificationsCubit, TrackerNotificationsState>(
      builder: (context, state) {
        final unread = state.notifications.where((item) => !item.read).length;
        return IconButton(
          tooltip: l10n.notifications,
          onPressed: () => TrackerNotificationsSheet.show(context),
          icon: Badge(
            isLabelVisible: unread > 0,
            label: Text('$unread'),
            child: Icon(Icons.notifications_outlined, color: color),
          ),
        );
      },
    );
  }
}
