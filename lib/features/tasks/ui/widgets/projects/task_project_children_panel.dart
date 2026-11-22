import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

/// Soft tree panel wrapping expanded subprojects.
class TaskProjectChildrenPanel extends StatelessWidget {
  const TaskProjectChildrenPanel({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(left: 18, top: 6),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 2,
              margin: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                color: AppColors.secondary.withValues(alpha: 0.35),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: isDark
                      ? scheme.surfaceContainerHighest.withValues(alpha: 0.35)
                      : const Color(0xFFEEF3FB),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
