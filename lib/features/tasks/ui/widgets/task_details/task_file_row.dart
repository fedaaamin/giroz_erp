import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_attachment.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_attachment_open.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_details_list_card.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_note_card_actions.dart';

class TaskFileRow extends StatelessWidget {
  const TaskFileRow({
    super.key,
    required this.attachment,
    this.onDelete,
  });

  final TaskAttachment attachment;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final name = attachment.displayName;
    final metaKind = _fileKind(name);
    final path = attachment.preferredPath;
    final canOpen = path.isNotEmpty;

    return TaskDetailsListCard(
      onTap: canOpen ? () => openTaskAttachment(context, attachment) : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_fileIcon(metaKind.kind), color: scheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(height: 1.4),
                ),
                if (metaKind.label.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    metaKind.label,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onDelete != null)
            TaskNoteCardActions(onDelete: onDelete)
          else if (canOpen)
            Icon(
              Icons.open_in_new_rounded,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
        ],
      ),
    );
  }
}

({String label, _TaskFileKind kind}) _fileKind(String fileName) {
  final lower = fileName.toLowerCase();
  final ext = fileName.contains('.')
      ? fileName.split('.').last.toUpperCase()
      : '';
  if (lower.endsWith('.png') ||
      lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg') ||
      lower.endsWith('.gif') ||
      lower.endsWith('.webp')) {
    return (label: ext, kind: _TaskFileKind.image);
  }
  if (lower.endsWith('.pdf') ||
      lower.endsWith('.doc') ||
      lower.endsWith('.docx') ||
      lower.endsWith('.xls') ||
      lower.endsWith('.xlsx') ||
      lower.endsWith('.txt')) {
    return (label: ext, kind: _TaskFileKind.document);
  }
  return (label: ext, kind: _TaskFileKind.other);
}

IconData _fileIcon(_TaskFileKind kind) {
  return switch (kind) {
    _TaskFileKind.image => Icons.image_outlined,
    _TaskFileKind.document => Icons.description_outlined,
    _TaskFileKind.other => Icons.attach_file_rounded,
  };
}

enum _TaskFileKind { image, document, other }
