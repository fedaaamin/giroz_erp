import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Compact subproject row inside an expanded panel.
class TaskProjectChildRow extends StatelessWidget {
  const TaskProjectChildRow({
    super.key,
    required this.project,
    required this.onOpen,
    this.isExpanded = false,
    this.onToggleExpand,
  });

  final TaskProject project;
  final VoidCallback onOpen;
  final bool isExpanded;
  final VoidCallback? onToggleExpand;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final title = project.title.isEmpty ? l10n.projects : project.title;
    final canExpand = project.hasSubprojects && onToggleExpand != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: isDark
                ? scheme.surface.withValues(alpha: 0.55)
                : Colors.white.withValues(alpha: 0.9),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondary.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? scheme.onSurface
                            : AppColors.onSurface,
                      ),
                    ),
                    if (project.hasSubprojects)
                      Text(
                        '${project.subCount} ${l10n.subprojects}',
                        style: TextStyle(
                          fontSize: 11,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (canExpand)
                IconButton(
                  onPressed: onToggleExpand,
                  visualDensity: VisualDensity.compact,
                  icon: AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(
                      Icons.expand_more_rounded,
                      color: AppColors.secondary,
                    ),
                  ),
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
