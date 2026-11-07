import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_details_section_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class RequestDetailsNotesCard extends StatelessWidget {
  const RequestDetailsNotesCard({
    super.key,
    required this.notes,
    required this.accent,
  });

  final String notes;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final trimmed = notes.trim();
    if (trimmed.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RequestDetailsSectionLabel(label: l10n.details, accent: accent),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark
                ? accent.withValues(alpha: 0.12)
                : accent.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(14),
          ),
          child: SelectableText(
            trimmed,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: scheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
