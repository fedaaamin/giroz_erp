import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class ProjectDetailsSectionLabel extends StatelessWidget {
  const ProjectDetailsSectionLabel({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.4,
        color: isDark ? scheme.onSurfaceVariant : AppColors.secondary,
      ),
    );
  }
}
