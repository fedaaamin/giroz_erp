import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskDetailsAppBarActions extends StatelessWidget {
  const TaskDetailsAppBarActions({
    super.key,
    required this.isEditing,
    required this.onEdit,
    required this.onDelete,
    this.onMenu,
    this.foregroundColor,
  });

  final bool isEditing;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<String>? onMenu;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = foregroundColor ??
        (isDark ? Colors.white70 : AppColors.onSurfaceVariant);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: onEdit,
          tooltip: isEditing ? l10n.close : l10n.editTask,
          icon: Icon(
            isEditing ? Icons.close_rounded : Icons.edit_outlined,
            color: muted,
          ),
        ),
        IconButton(
          onPressed: onDelete,
          tooltip: l10n.deleteTask,
          icon: Icon(
            Icons.delete_outline_rounded,
            color: foregroundColor ?? AppColors.danger,
          ),
        ),
        if (onMenu != null)
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert_rounded, color: muted),
            onSelected: onMenu,
            itemBuilder: (_) => [
              PopupMenuItem(value: 'Duplicate', child: Text(l10n.duplicate)),
              PopupMenuItem(value: 'Archive', child: Text(l10n.archive)),
            ],
          ),
      ],
    );
  }
}
