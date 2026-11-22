import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/task_project_card_action.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskProjectCard extends StatelessWidget {
  const TaskProjectCard({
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

  String get _initial {
    final title = project.title.trim();
    if (title.isEmpty) return 'P';
    return title.substring(0, 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final title = project.title.isEmpty ? l10n.projects : project.title;
    final memberCount = project.userIds.length;
    final canExpand = project.hasSubprojects && onToggleExpand != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [scheme.surfaceContainerHigh, scheme.surface]
                  : [Colors.white, const Color(0xFFF7FAFF)],
            ),
            color: isDark
                ? scheme.surfaceContainerHigh.withValues(alpha: 0.75)
                : Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark
                  ? scheme.outline.withValues(alpha: 0.28)
                  : Colors.white,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF004AC6).withValues(alpha: 0.07),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.secondary.withValues(
                  alpha: isDark ? 0.28 : 0.12,
                ),
                child: Text(
                  _initial,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark ? scheme.onSurface : AppColors.secondary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: isDark
                            ? scheme.onSurface
                            : AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      project.description.isNotEmpty
                          ? project.description
                          : (project.hasSubprojects
                              ? '${project.subCount} ${l10n.subprojects}'
                              : l10n.allTasks),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (memberCount > 0) ...[
                      const SizedBox(height: 6),
                      Text(
                        '$memberCount',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondary.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 4),
              TaskProjectCardAction(
                hasSubprojects: project.hasSubprojects,
                isExpanded: isExpanded,
                onToggleExpand: canExpand ? onToggleExpand : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
