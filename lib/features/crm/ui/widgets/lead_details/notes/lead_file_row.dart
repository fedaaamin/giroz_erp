import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_attachment.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/notes/lead_attachment_open.dart';

class LeadFileRow extends StatelessWidget {
  const LeadFileRow({super.key, required this.file});

  final LeadAttachment file;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final meta = _fileMeta(file);
    final canOpen = file.path.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Theme.of(context).brightness == Brightness.dark
            ? scheme.surfaceContainerLow
            : Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: canOpen ? () => openLeadAttachment(context, file) : null,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.7),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(_fileIcon(file.kind), color: scheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(file.name, overflow: TextOverflow.ellipsis),
                      if (file.fileType.isNotEmpty)
                        Text(
                          file.fileType,
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      if (meta.isNotEmpty)
                        Text(
                          meta,
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (canOpen)
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _fileMeta(LeadAttachment file) {
  final user = file.createdByUser.trim();
  final time = file.createdAtLabel.trim();
  if (user.isEmpty) return time;
  if (time.isEmpty) return user;
  return '$user • $time';
}

IconData _fileIcon(LeadAttachmentKind kind) {
  return switch (kind) {
    LeadAttachmentKind.image => Icons.image_outlined,
    LeadAttachmentKind.document => Icons.description_outlined,
    LeadAttachmentKind.other => Icons.attach_file_rounded,
  };
}
