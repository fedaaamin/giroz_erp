import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_details_section_card.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_document_row.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_profile_models.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrEmployeeDetailsDocumentsSection extends StatelessWidget {
  const HrEmployeeDetailsDocumentsSection({
    super.key,
    required this.documents,
    required this.l10n,
    required this.isDark,
    required this.scheme,
    required this.onUploadDoc,
    required this.onDownloadDoc,
  });

  final List<HrDocItem> documents;
  final AppLocalizations l10n;
  final bool isDark;
  final ColorScheme scheme;
  final VoidCallback onUploadDoc;
  final void Function(HrDocItem doc) onDownloadDoc;

  @override
  Widget build(BuildContext context) {
    return HrDetailsSectionCard(
      title: l10n.documents,
      isDark: isDark,
      scheme: scheme,
      trailing: FilledButton.icon(
        onPressed: onUploadDoc,
        icon: const Icon(Icons.upload_rounded, size: 18),
        label: Text(l10n.uploadNew),
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF2563EB),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      child: Column(
        children: [
          for (var i = 0; i < documents.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            HrDocumentRow(
              doc: documents[i],
              scheme: scheme,
              isDark: isDark,
              onDownload: () => onDownloadDoc(documents[i]),
            ),
          ],
        ],
      ),
    );
  }
}
