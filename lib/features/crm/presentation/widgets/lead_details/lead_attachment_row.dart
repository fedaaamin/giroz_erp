import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_attachment.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/lead_attachment_display.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class LeadAttachmentRow extends StatelessWidget {
  const LeadAttachmentRow({
    super.key,
    required this.file,
    required this.dateFmt,
    required this.busy,
    required this.onDownload,
    required this.onRemove,
  });

  final LeadAttachment file;
  final DateFormat dateFmt;
  final bool busy;
  final VoidCallback onDownload;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final icon = leadAttachmentIconFor(file);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: Row(
        children: [
          Icon(icon.$1, color: icon.$2),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  '${leadAttachmentSizeLabel(file.sizeBytes)} • ${dateFmt.format(file.addedAt).toUpperCase()}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.crmSaveFiles,
            onPressed: busy ? null : onDownload,
            icon: Icon(Icons.download_rounded, color: scheme.outline),
          ),
          IconButton(
            tooltip: l10n.delete,
            onPressed: busy ? null : onRemove,
            icon: Icon(
              Icons.delete_outline_rounded,
              color: AppColors.danger.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}
