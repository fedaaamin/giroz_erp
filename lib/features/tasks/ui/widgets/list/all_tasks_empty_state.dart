import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AllTasksEmptyState extends StatelessWidget {
  const AllTasksEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.secondary.withValues(alpha: 0.35),
            ),
          ),
          Container(
            width: 2,
            height: 28,
            color: isDark
                ? Colors.white.withValues(alpha: 0.12)
                : AppColors.outlineVariant,
          ),
          Text(
            l10n.noTasks,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white54 : AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
