import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

/// Soft tree panel wrapping expanded subprojects.
class TaskProjectChildrenPanel extends StatelessWidget {
  const TaskProjectChildrenPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(left: 18, top: 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isDark
              ? scheme.surfaceContainerHighest.withValues(alpha: 0.35)
              : const Color(0xFFEEF3FB),
          border: Border(
            left: BorderSide(
              color: AppColors.secondary.withValues(alpha: 0.45),
              width: 2,
            ),
          ),
        ),
        child: Padding(padding: const EdgeInsets.all(8), child: child),
      ),
    );
  }
}
