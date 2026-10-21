import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class SalesDetailsAppBar extends StatelessWidget {
  const SalesDetailsAppBar({
    super.key,
    required this.title,
    this.onHome,
    this.homeTooltip,
    this.showHome = true,
    this.actions = const [],
  });

  final String title;
  final VoidCallback? onHome;
  final String? homeTooltip;
  final bool showHome;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final iconColor = isDark ? scheme.onSurface : AppColors.onSurface;

    return SafeArea(
      bottom: false,
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(
              Icons.arrow_back_rounded,
              color: iconColor,
            ),
          ),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: iconColor,
              ),
            ),
          ),
          ...actions,
          if (showHome)
            IconButton(
              tooltip: homeTooltip,
              onPressed: () {
                if (onHome != null) {
                  Navigator.of(context).pop();
                  onHome!();
                } else {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              },
              icon: Icon(
                Icons.home_outlined,
                color: iconColor,
              ),
            ),
        ],
      ),
    );
  }
}
