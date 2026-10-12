import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/notes/lead_note_card_actions.dart';

class LeadNoteCard extends StatelessWidget {
  const LeadNoteCard({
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? scheme.surfaceContainerLow
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(text, style: const TextStyle(height: 1.4))),
                LeadNoteCardActions(onEdit: onEdit, onDelete: onDelete),
              ],
            ),
            if (meta.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                meta,
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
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
