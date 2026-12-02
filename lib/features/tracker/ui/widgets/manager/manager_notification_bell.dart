import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_notifications_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_notification_bell_button.dart';

/// App bar bell with unread badge. Opens the supervisor notification list.
class ManagerNotificationBell extends StatelessWidget {
  const ManagerNotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<TrackerNotificationsCubit>()..load(TrackerFieldRole.supervisor),
      child: const ManagerNotificationBellButton(),
    );
  }
}
