import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class ProjectHomeSectionTitle extends StatelessWidget {
  const ProjectHomeSectionTitle({
    super.key,
    required this.title,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.15,
              color: isDark
                  ? scheme.onSurface.withValues(alpha: 0.55)
                  : AppColors.onSurfaceVariant,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
