import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/task_scope_clear_button.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// App-bar center: icon tile + stacked title (All Tasks / project).
class TaskScopeBar extends StatelessWidget {
  const TaskScopeBar({
    super.key,
    this.projectTitle,
    required this.fallbackTitle,
    this.onClear,
  });

  final String? projectTitle;
  final String fallbackTitle;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedTitle = projectTitle?.trim() ?? '';
    final isScoped = selectedTitle.isNotEmpty;
    final label = isScoped ? selectedTitle : fallbackTitle;

    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            color: isScoped
                ? (isDark
                    ? scheme.surfaceContainerHighest
                    : const Color(0xFFEEF3FB))
                : AppColors.secondary,
            border: isScoped
                ? Border.all(
                    color: isDark
                        ? scheme.outline.withValues(alpha: 0.3)
                        : AppColors.secondary.withValues(alpha: 0.15),
                  )
                : null,
          ),
          child: Icon(
            isScoped ? Icons.folder_open_rounded : Icons.view_list_rounded,
            size: 18,
            color: isScoped ? AppColors.secondary : Colors.white,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isScoped)
                Text(
                  l10n.projects.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              if (isScoped) const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
            ],
          ),
        ),
        if (isScoped && onClear != null)
          TaskScopeClearButton(
            onPressed: onClear!,
            tooltip: l10n.allTasks,
          ),
      ],
    );
  }
}
