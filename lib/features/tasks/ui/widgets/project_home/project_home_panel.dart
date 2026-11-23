import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

/// Shared modern surface for project-home dashboard blocks.
class ProjectHomePanel extends StatelessWidget {
  const ProjectHomePanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: isDark
            ? scheme.surfaceContainerHigh.withValues(alpha: 0.72)
            : Colors.white.withValues(alpha: 0.96),
        border: Border.all(
          color: isDark
              ? scheme.outlineVariant.withValues(alpha: 0.22)
              : const Color(0xFFE7EDF6),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withValues(alpha: isDark ? 0.08 : 0.06),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}
