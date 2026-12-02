import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_module_app_bar.dart';

/// Hub tab chrome: shared module app bar + page body.
class TrackerTabShell extends StatelessWidget {
  const TrackerTabShell({
    super.key,
    required this.title,
    required this.child,
    this.onHome,
    this.actions,
    this.onAvatar,
  });

  final String title;
  final Widget child;
  final VoidCallback? onHome;
  final List<Widget>? actions;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TrackerModuleAppBar(
          onHome: onHome,
          title: title,
          actions: actions,
          onAvatar: onAvatar,
        ),
        Expanded(child: child),
      ],
    );
  }
}
