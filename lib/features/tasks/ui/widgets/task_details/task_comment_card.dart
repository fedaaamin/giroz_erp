import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_comment.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_comment_reply.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_comment_avatar.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_comment_reply_tile.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class TaskCommentCard extends StatefulWidget {
  const TaskCommentCard({
    super.key,
    required this.comment,
    required this.dateFormat,
    this.onEdit,
    this.onDelete,
    this.onAddReply,
    this.onEditReply,
    this.onDeleteReply,
  });

  final TaskComment comment;
  final DateFormat dateFormat;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onAddReply;
  final ValueChanged<TaskCommentReply>? onEditReply;
  final ValueChanged<TaskCommentReply>? onDeleteReply;

  @override
  State<TaskCommentCard> createState() => _TaskCommentCardState();
}

class _TaskCommentCardState extends State<TaskCommentCard> {
  bool _repliesExpanded = false;

  @override
  void didUpdateWidget(TaskCommentCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldCount = oldWidget.comment.replies.length;
    final nextCount = widget.comment.replies.length;
    if (nextCount > oldCount) {
      _repliesExpanded = true;
    }
  }

  void _onReplyCountTap() {
    final replyCount = widget.comment.replies.length;
    if (replyCount == 0) {
      widget.onAddReply?.call();
      return;
    }
    setState(() => _repliesExpanded = !_repliesExpanded);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final comment = widget.comment;
    final created = comment.createdAt;
    final when = created == null ? '' : widget.dateFormat.format(created);
    final author = comment.displayAuthor;
    final muted = isDark ? Colors.white54 : const Color(0xFF9AA3AF);
    final replyCount = comment.replies.length;
    final showReplies = _repliesExpanded && replyCount > 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 10, 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF151C26) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TaskCommentAvatar(name: author),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF111827),
                      ),
                    ),
                    if (when.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        when,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.onEdit != null)
                IconButton(
                  tooltip: l10n.edit,
                  onPressed: widget.onEdit,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.edit_outlined, size: 18, color: muted),
                ),
              if (widget.onDelete != null)
                IconButton(
                  tooltip: l10n.delete,
                  onPressed: widget.onDelete,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: AppColors.danger.withValues(alpha: 0.85),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            comment.commentText,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.4,
              color: isDark ? Colors.white : const Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : const Color(0xFFE5E7EB),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              InkWell(
                onTap: _onReplyCountTap,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        showReplies
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.reply_rounded,
                        size: 18,
                        color: showReplies ? AppColors.secondary : muted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$replyCount ${l10n.reply}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: showReplies ? AppColors.secondary : muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (widget.onAddReply != null) ...[
                const SizedBox(width: 4),
                TextButton(
                  onPressed: widget.onAddReply,
                  style: TextButton.styleFrom(
                    foregroundColor: muted,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(l10n.reply),
                ),
              ],
            ],
          ),
          if (showReplies) ...[
            const SizedBox(height: 8),
            for (var i = 0; i < comment.replies.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              TaskCommentReplyTile(
                reply: comment.replies[i],
                dateFormat: widget.dateFormat,
                onEdit: widget.onEditReply == null
                    ? null
                    : () => widget.onEditReply!(comment.replies[i]),
                onDelete: widget.onDeleteReply == null
                    ? null
                    : () => widget.onDeleteReply!(comment.replies[i]),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
