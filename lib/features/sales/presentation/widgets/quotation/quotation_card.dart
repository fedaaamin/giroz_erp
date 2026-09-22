import 'package:flutter/material.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/sales/domain/entities/quotation.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_document_meta_cell.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/quotation/quotation_card_header.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/quotation/quotation_card_status.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class QuotationCard extends StatelessWidget {
  const QuotationCard({
    super.key,
    required this.quotation,
    this.onTap,
  });

  final Quotation quotation;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toString();
    final money = NumberFormat('#,##0.00');
    final status = quotationCardStatusStyle(quotation.status, isDark);
    final expiryExpired =
        quotation.status.toLowerCase() == 'expired' ||
            (quotation.expiryDate != null &&
                quotation.expiryDate!.isBefore(DateTime.now()) &&
                quotation.status.toLowerCase() != 'draft');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainerLow : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.35),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              QuotationCardHeader(
                quotation: quotation,
                status: status,
                money: money,
              ),
              const SizedBox(height: 18),
              Divider(
                height: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.25),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SalesDocumentMetaCell(
                      label: l10n.date,
                      value: AppDateFormatter.short(
                        quotation.createdAt,
                        locale: locale,
                      ),
                      muted: true,
                    ),
                  ),
                  Expanded(
                    child: SalesDocumentMetaCell(
                      label: l10n.expiry,
                      value: quotation.expiryDate == null
                          ? '—'
                          : AppDateFormatter.short(
                              quotation.expiryDate!,
                              locale: locale,
                            ),
                      emphasize: true,
                      danger: expiryExpired,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
