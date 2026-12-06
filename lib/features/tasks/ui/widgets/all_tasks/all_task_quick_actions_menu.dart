import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/ui/screens/all_tasks_screen.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AllTaskQuickActionsMenu extends StatelessWidget {
  const AllTaskQuickActionsMenu({
    super.key,
    required this.onQuickAction,
    this.iconColor,
  });

  final ValueChanged<TaskQuickAction> onQuickAction;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<TaskQuickAction>(
      tooltip: l10n.quickActionsTooltip,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      icon: Icon(Icons.more_horiz_rounded, size: 20, color: iconColor),
      onSelected: onQuickAction,
      itemBuilder: (context) => [
        PopupMenuItem(
          value: TaskQuickAction.edit,
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.edit_outlined),
            title: Text(l10n.editTask),
          ),
        ),
        PopupMenuItem(
          value: TaskQuickAction.changeStatus,
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.swap_horiz_rounded),
            title: Text(l10n.changeStatus),
          ),
        ),
        PopupMenuItem(
          value: TaskQuickAction.assignUsers,
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person_add_alt_1_outlined),
            title: Text(l10n.assignUsers),
          ),
        ),
        PopupMenuItem(
          value: TaskQuickAction.delete,
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.delete_outline, color: AppColors.danger),
            title: Text(
              l10n.deleteTask,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ),
      ],
    );
  }
}
