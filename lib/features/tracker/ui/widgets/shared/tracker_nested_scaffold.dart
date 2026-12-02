import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_module_app_bar.dart';

/// Pushed tracker screen: gradient backdrop + module bar with back + body.
class TrackerNestedScaffold extends StatelessWidget {
  const TrackerNestedScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: floatingActionButton,
        body: Column(
          children: [
            TrackerModuleAppBar(
              title: title,
              showBack: true,
              actions: actions,
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
