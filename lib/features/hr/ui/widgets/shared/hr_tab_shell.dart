import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_module_app_bar.dart';

class HrTabShell extends StatelessWidget {
  const HrTabShell({
    super.key,
    required this.title,
    required this.child,
    this.onHome,
    this.onAvatar,
    this.onDashboard,
  });

  final String title;
  final Widget child;
  final VoidCallback? onHome;
  final VoidCallback? onAvatar;
  final VoidCallback? onDashboard;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        HrModuleAppBar(
          onHome: onHome,
          title: title,
          onAvatar: onAvatar,
          onDashboard: onDashboard,
        ),
        Expanded(child: child),
      ],
    );
  }
}
