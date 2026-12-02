import 'package:flutter/material.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/tracker/ui/screens/manager_view/assign_task_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/manager_view/build_itinerary_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/manager_view/rep_detail_page.dart';

/// Push helpers for manager tracker screens.
Future<void> openRepDetail(BuildContext context, String userId) {
  return Navigator.of(context).push(
    AppPageRoute<void>(
      builder: (_) => RepDetailPage(userId: userId),
    ),
  );
}

Future<void> openAssignTask(BuildContext context, {String? userId}) {
  return Navigator.of(context).push(
    AppPageRoute<void>(
      builder: (_) => AssignTaskPage(preselectedUserId: userId),
    ),
  );
}

Future<void> openBuildItinerary(BuildContext context, {String? userId}) {
  return Navigator.of(context).push(
    AppPageRoute<void>(
      builder: (_) => BuildItineraryPage(preselectedUserId: userId),
    ),
  );
}
