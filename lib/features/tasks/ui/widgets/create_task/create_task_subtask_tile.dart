import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/update_task_request.dart';

class CreateTaskSubtaskTile extends StatelessWidget {
  const CreateTaskSubtaskTile({
    super.key,
    required this.subTask,
    required this.onEdit,
    required this.onDelete,
  });

  final UpdateSubTaskRequest subTask;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final description = subTask.description.trim();

    return Material(
      color: isDark
          ? Colors.white.withValues(alpha: 0.04)
          : const Color(0xFFF3F6FB),
      borderRadius: BorderRadius.circular(12),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        leading: const Icon(
          Icons.account_tree_outlined,
          color: AppColors.secondary,
          size: 20,
        ),
        title: Text(
          subTask.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        subtitle: description.isEmpty
            ? null
            : Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? Colors.white54
                      : AppColors.onSurfaceVariant,
                ),
              ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, size: 18),
              visualDensity: VisualDensity.compact,
            ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        onTap: onEdit,
      ),
    );
  }
}
