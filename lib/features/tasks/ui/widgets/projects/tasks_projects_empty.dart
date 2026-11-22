import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TasksProjectsEmpty extends StatelessWidget {
  const TasksProjectsEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [scheme.surfaceContainerHigh, scheme.surface]
                      : [Colors.white, const Color(0xFFF7FAFF)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF004AC6).withValues(alpha: 0.07),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(
                Icons.account_tree_outlined,
                color: AppColors.secondary.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.noResults,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: isDark ? scheme.onSurface : AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
