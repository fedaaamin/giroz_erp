import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_details_list_card.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_note_card_actions.dart';

class TaskNoteCard extends StatelessWidget {
  const TaskNoteCard({
    super.key,
    required this.text,
    this.userName = '',
    this.createdAtLabel = '',
    this.onEdit,
    this.onDelete,
  });

  final String text;
  final String userName;
  final String createdAtLabel;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final meta = _meta(userName, createdAtLabel);

    return TaskDetailsListCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(text, style: const TextStyle(height: 1.4)),
              ),
              TaskNoteCardActions(onEdit: onEdit, onDelete: onDelete),
            ],
          ),
          if (meta.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              meta,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

String _meta(String userName, String createdAtLabel) {
  final user = userName.trim();
  final time = createdAtLabel.trim();
  if (user.isEmpty) return time;
  if (time.isEmpty) return user;
  return '$user • $time';
}
