import 'package:flutter/material.dart';
import 'package:giroz_erp/core/helpers/date_formatter.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_document_meta_cell.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_card/quotation_card_actions.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_card/quotation_card_header.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_card/quotation_card_status.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class QuotationCard extends StatelessWidget {
  const QuotationCard({
    super.key,
    required this.quotation,
    this.onTap,
    this.onConfirm,
    this.onConvertToOrder,
  });

  final Quotation quotation;
  final VoidCallback? onTap;
  final Future<void> Function()? onConfirm;
  final Future<void> Function()? onConvertToOrder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toString();
    final money = NumberFormat('#,##0.00');
    final statusLabel = quotation.status.toLowerCase();
    final status = quotationCardStatusStyle(
      isDark: isDark,
      severity: quotation.statusInfo?.severity,
      label: quotation.status,
    );
    final isDraft = statusLabel == 'draft';
    final expiryExpired = statusLabel == 'expired' ||
        (quotation.expiryDate != null &&
            quotation.expiryDate!.isBefore(DateTime.now()) &&
            !isDraft);
    final showActions =
        quotation.canConfirm || quotation.canConvertToOrder;

    return Ink(
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 30,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(

        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: EdgeInsets.fromLTRB(15, 15, 15, showActions ? 0 : 15),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    QuotationCardHeader(
                      quotation: quotation,
                      status: status,
                      money: money,
                    ),
                    const SizedBox(height: 18),
                    Divider(
                      height: 1,
                      color:
                          scheme.outlineVariant.withValues(alpha: 0.25),
                    ),
                    const SizedBox(height: 14),
                    Row(
                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        FittedBox(
                          child: SalesDocumentMetaCell(
                            label: l10n.date,
                            value: AppDateFormatter.short(
                              quotation.createdAt,
                              locale: locale,
                            ),
                            muted: true,
                          ),
                        ),
                        FittedBox(
                          child: SalesDocumentMetaCell(
                            label: l10n.expiry,
                            value: quotation.expiryDate == null
                                ? '—'
                                :
                            AppDateFormatter.short(
                                    quotation.expiryDate!,
                                    locale: locale,
                                  ),
                            emphasize: true,
                            danger: expiryExpired,
                          ),
                        ),
                      ],
                    ),
                    if (showActions) const SizedBox(height: 14),
                  ],
                ),
              ),
            ),
          ),
          if (showActions)
            QuotationCardActions(
              quotation: quotation,
              onConfirm: onConfirm,
              onConvertToOrder: onConvertToOrder,
            ),
        ],
      ),
    );
  }
}
