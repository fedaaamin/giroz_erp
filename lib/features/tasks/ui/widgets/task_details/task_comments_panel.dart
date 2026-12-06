import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_comment.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_comment_reply.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_comment_card.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_tab_empty_state.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_tab_section_header.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class TaskCommentsPanel extends StatelessWidget {
  const TaskCommentsPanel({
    super.key,
    required this.comments,
    this.onAddComment,
    this.onEditComment,
    this.onDeleteComment,
    this.onAddReply,
    this.onEditReply,
    this.onDeleteReply,
  });

  final List<TaskComment> comments;
  final VoidCallback? onAddComment;
  final ValueChanged<TaskComment>? onEditComment;
  final ValueChanged<TaskComment>? onDeleteComment;
  final ValueChanged<TaskComment>? onAddReply;
  final ValueChanged<TaskCommentReply>? onEditReply;
  final ValueChanged<TaskCommentReply>? onDeleteReply;

  static final _dateFormat = DateFormat('MM/dd/yyyy hh:mm a');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TaskTabSectionHeader(
          title: l10n.comments,
          actionLabel: l10n.crmAddComment,
          onAction: onAddComment,
        ),
        const SizedBox(height: 12),
        if (comments.isEmpty)
          TaskTabEmptyState(
            icon: Icons.chat_bubble_outline_rounded,
            message: l10n.noComments,
          )
        else
          for (var i = 0; i < comments.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            TaskCommentCard(
              key: ValueKey(comments[i].id),
              comment: comments[i],
              dateFormat: _dateFormat,
              onEdit: onEditComment == null
                  ? null
                  : () => onEditComment!(comments[i]),
              onDelete: onDeleteComment == null
                  ? null
                  : () => onDeleteComment!(comments[i]),
              onAddReply: onAddReply == null
                  ? null
                  : () => onAddReply!(comments[i]),
              onEditReply: onEditReply,
              onDeleteReply: onDeleteReply,
            ),
          ],
      ],
    );
  }
}
