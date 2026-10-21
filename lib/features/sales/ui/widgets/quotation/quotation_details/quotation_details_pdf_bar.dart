import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/order_details/order_secondary_action.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationDetailsPdfBar extends StatelessWidget {
  const QuotationDetailsPdfBar({
    super.key,
    required this.onDownloadPdf,
    this.enabled = true,
  });

  final VoidCallback onDownloadPdf;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        color: isDark ? scheme.surface.withValues(alpha: 0.95) : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: IgnorePointer(
            ignoring: !enabled,
            child: OrderSecondaryAction(
              icon: Icons.picture_as_pdf_outlined,
              label: l10n.downloadPdf,
              onTap: onDownloadPdf,
            ),
          ),
        ),
      ),
    );
  }
}
