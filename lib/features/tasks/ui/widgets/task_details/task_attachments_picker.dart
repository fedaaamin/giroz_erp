import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_attachment.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_file_row.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_tab_empty_state.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_tab_section_header.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskAttachmentsPicker extends StatelessWidget {
  const TaskAttachmentsPicker({
    super.key,
    required this.attachments,
    required this.onPickFile,
    this.isEditing = false,
    this.onDeleteFile,
  });

  final List<TaskAttachment> attachments;
  final VoidCallback onPickFile;
  final bool isEditing;
  final ValueChanged<int>? onDeleteFile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TaskTabSectionHeader(
          title: l10n.attachments,
          actionLabel: l10n.chooseFile,
          actionIcon: Icons.add_rounded,
          onAction: isEditing ? onPickFile : null,
        ),
        const SizedBox(height: 16),
        if (attachments.isEmpty)
          TaskTabEmptyState(
            icon: Icons.attach_file_rounded,
            message: l10n.crmNoFiles,
          )
        else
          for (var i = 0; i < attachments.length; i++)
            TaskFileRow(
              attachment: attachments[i],
              onDelete: isEditing && onDeleteFile != null
                  ? () => onDeleteFile!(i)
                  : null,
            ),
      ],
    );
  }
}
