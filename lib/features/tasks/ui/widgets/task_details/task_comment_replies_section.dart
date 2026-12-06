import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_comment_reply.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_comment_reply_tile.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class TaskCommentRepliesSection extends StatefulWidget {
  const TaskCommentRepliesSection({
    super.key,
    required this.replies,
    required this.dateFormat,
    this.onEditReply,
    this.onDeleteReply,
  });

  final List<TaskCommentReply> replies;
  final DateFormat dateFormat;
  final ValueChanged<TaskCommentReply>? onEditReply;
  final ValueChanged<TaskCommentReply>? onDeleteReply;

  @override
  State<TaskCommentRepliesSection> createState() =>
      _TaskCommentRepliesSectionState();
}

class _TaskCommentRepliesSectionState extends State<TaskCommentRepliesSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final replies = widget.replies;
    if (replies.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? Colors.white70 : AppColors.secondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(
                  _expanded
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  size: 18,
                  color: color,
                ),
                const SizedBox(width: 2),
                Text(
                  l10n.viewReplies(replies.length),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_expanded) ...[
          const SizedBox(height: 6),
          for (var i = 0; i < replies.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            TaskCommentReplyTile(
              reply: replies[i],
              dateFormat: widget.dateFormat,
              onEdit: widget.onEditReply == null
                  ? null
                  : () => widget.onEditReply!(replies[i]),
              onDelete: widget.onDeleteReply == null
                  ? null
                  : () => widget.onDeleteReply!(replies[i]),
            ),
          ],
        ],
      ],
    );
  }
}
