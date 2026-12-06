import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_comment_reply.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_comment_avatar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class TaskCommentReplyTile extends StatelessWidget {
  const TaskCommentReplyTile({
    super.key,
    required this.reply,
    required this.dateFormat,
    this.onEdit,
    this.onDelete,
  });

  final TaskCommentReply reply;
  final DateFormat dateFormat;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final created = reply.createdAt;
    final when = created == null ? '' : dateFormat.format(created);
    final author = reply.displayAuthor;
    final muted = isDark ? Colors.white54 : const Color(0xFF9AA3AF);

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 6, 10),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TaskCommentAvatar(name: author, size: 32),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : const Color(0xFF111827),
                        ),
                      ),
                    ),
                    if (onEdit != null)
                      IconButton(
                        tooltip: l10n.edit,
                        onPressed: onEdit,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(Icons.edit_outlined, size: 16, color: muted),
                      ),
                    if (onDelete != null)
                      IconButton(
                        tooltip: l10n.delete,
                        onPressed: onDelete,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          size: 16,
                          color: AppColors.danger.withValues(alpha: 0.85),
                        ),
                      ),
                  ],
                ),
                if (when.isNotEmpty)
                  Text(when, style: TextStyle(fontSize: 11, color: muted)),
                const SizedBox(height: 6),
                Text(
                  reply.replyText,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                    color: isDark ? Colors.white : const Color(0xFF374151),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
