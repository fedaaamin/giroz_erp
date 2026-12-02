import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_notifications_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_printing_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_tasks_cubit.dart';

/// Creates the salesman cubits once per hub and binds them to the signed-in user.
class TrackerEmployeeProviders extends StatelessWidget {
  const TrackerEmployeeProviders({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    if (authState is! AuthSuccess) return child;
    final user = authState.user;
    final role = user.role.isManager
        ? TrackerFieldRole.supervisor
        : TrackerFieldRole.salesman;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<TrackerSessionCubit>()
            ..bindUser(userId: user.id, role: role, userName: user.displayName)
            ..syncToday(),
        ),
        BlocProvider(
          create: (_) => sl<TrackerNotificationsCubit>()..load(role),
        ),
        BlocProvider(create: (_) => sl<TrackerTasksCubit>()..load(user.id)),
        BlocProvider(create: (_) => sl<TrackerPrintingCubit>()),
      ],
      child: child,
    );
  }
}
