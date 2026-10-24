import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/details/sales_details_app_bar.dart';

class ReturnDetailsShell extends StatelessWidget {
  const ReturnDetailsShell({
    super.key,
    required this.title,
    required this.homeTooltip,
    required this.child,
    this.onHome,
  });

  final String title;
  final String homeTooltip;
  final VoidCallback? onHome;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            SalesDetailsAppBar(
              title: title,
              onHome: onHome,
              homeTooltip: homeTooltip,
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
