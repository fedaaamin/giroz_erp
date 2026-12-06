import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TasksKanbanToolbar extends StatelessWidget {
  const TasksKanbanToolbar({
    super.key,
    required this.statusTitle,
    required this.onClearStatus,
  });

  final String? statusTitle;
  final VoidCallback onClearStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          FilledButton.icon(
            onPressed: onClearStatus,
            style: FilledButton.styleFrom(
              backgroundColor: statusTitle == null
                  ? AppColors.secondaryBright
                  : scheme.surfaceContainerHigh,
              foregroundColor: statusTitle == null
                  ? Colors.white
                  : scheme.onSurface,
            ),
            icon: const Icon(Icons.apps_rounded, size: 18),
            label: Text(l10n.allTasks),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              statusTitle == null
                  ? l10n.crmShowingAllStages
                  : l10n.crmShowingStage(statusTitle!),
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
