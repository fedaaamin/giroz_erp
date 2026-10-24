import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/document/sales_document_status_badge.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_card/quotation_card_status.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationDetailsHeader extends StatelessWidget {
  const QuotationDetailsHeader({super.key, required this.quotation});

  final Quotation quotation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusStyle = quotationCardStatusStyle(
      isDark: isDark,
      severity: quotation.statusInfo?.severity,
      label: quotation.status,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.reference.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '#${quotation.number}',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
            ],
          ),
        ),
        SalesDocumentStatusBadge(
          label: quotation.status,
          style: statusStyle,
          glowShadow: true,
        ),
      ],
    );
  }
}
