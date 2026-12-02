import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_notifications_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_printing_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_tasks_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/config/tracker_module_config.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_hub_scope.dart';

/// Opens tracker pages above the hub and keeps hub cubits available to them.
abstract final class TrackerNavigator {
  static const String pageRouteName = 'tracker_page';

  /// Pushes [page] with the hub cubits re-provided (routes sit above the hub).
  static Future<T?> push<T>(BuildContext context, Widget page) {
    final sessionCubit = context.read<TrackerSessionCubit>();
    final notificationsCubit = context.read<TrackerNotificationsCubit>();
    final tasksCubit = context.read<TrackerTasksCubit>();
    final printingCubit = context.read<TrackerPrintingCubit>();
    final hubScope = TrackerHubScope.of(context);
    return Navigator.of(context).push<T>(
      AppPageRoute<T>(
        settings: const RouteSettings(name: pageRouteName),
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: sessionCubit),
            BlocProvider.value(value: notificationsCubit),
            BlocProvider.value(value: tasksCubit),
            BlocProvider.value(value: printingCubit),
          ],
          child: TrackerHubScope(
            selectTab: hubScope.selectTab,
            child: AppScaffoldBackground(child: page),
          ),
        ),
      ),
    );
  }

  /// Closes every tracker page and shows [tab] in the hub.
  static void goToTab(BuildContext context, TrackerTabId tab) {
    final hubScope = TrackerHubScope.of(context);
    Navigator.of(
      context,
    ).popUntil((route) => route.settings.name != pageRouteName);
    hubScope.selectTab(tab);
  }
}
