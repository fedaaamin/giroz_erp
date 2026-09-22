import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/sales/domain/entities/quotation.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_details_customer_card.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_details_field_deco.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_details_header.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/quotation/quotation_details/quotation_date_card.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/quotation/quotation_details/quotation_info_row.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/quotation/quotation_line_item_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class QuotationDetailsBody extends StatelessWidget {
  const QuotationDetailsBody({super.key, required this.quotation});

  final Quotation quotation;

  String _currencyLabel(AppLocalizations l10n) {
    return switch (quotation.currency.toUpperCase()) {
      'USD' => l10n.usDollar,
      'EUR' => l10n.euro,
      _ => l10n.egyptianPound,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toString();
    final money = NumberFormat('#,##0.00');
    final total =
        quotation.lineItems.isEmpty ? quotation.amount : quotation.itemsTotal;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      children: [
        SalesDetailsHeader(
          referenceLabel: l10n.reference,
          referenceValue: '#${quotation.number}',
          status: quotation.status,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: QuotationDateCard(
                icon: Icons.calendar_today_outlined,
                label: l10n.startDate,
                value: AppDateFormatter.short(
                  quotation.createdAt,
                  locale: locale,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuotationDateCard(
                icon: Icons.event_busy_outlined,
                label: l10n.expiryDateLabel,
                value: quotation.expiryDate == null
                    ? '—'
                    : AppDateFormatter.short(
                        quotation.expiryDate!,
                        locale: locale,
                      ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SalesDetailsCustomerCard(
          name: quotation.customerName,
          subtitle: quotation.leadName == null
              ? null
              : Row(
                  children: [
                    Icon(
                      Icons.hub_outlined,
                      size: 14,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '${l10n.lead}: ${quotation.leadName}',
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
          children: [
            const SizedBox(height: 16),
            Divider(color: scheme.outlineVariant.withValues(alpha: 0.45)),
            const SizedBox(height: 14),
            Text(
              l10n.totalAmount,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: money.format(total),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.secondary,
                    ),
                  ),
                  TextSpan(
                    text: ' ${quotation.currency}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        QuotationInfoRow(
          icon: Icons.payments_outlined,
          label: l10n.currencyLabel,
          value: _currencyLabel(l10n),
        ),
        const SizedBox(height: 10),
        QuotationInfoRow(
          icon: Icons.credit_card_outlined,
          label: l10n.paymentTerms,
          value: quotation.paymentTerm ?? '—',
        ),
        const SizedBox(height: 10),
        QuotationInfoRow(
          icon: Icons.badge_outlined,
          label: l10n.associatedBy,
          value: quotation.associatedBy ?? '—',
        ),
        const SizedBox(height: 20),
        SalesDetailsSectionLabel(l10n.lineItems),
        const SizedBox(height: 8),
        if (quotation.lineItems.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              l10n.noItemsAddedYet,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          )
        else
          ...List.generate(quotation.lineItems.length, (i) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: QuotationLineItemCard(
                index: i + 1,
                item: quotation.lineItems[i],
                currency: quotation.currency,
              ),
            );
          }),
        if (quotation.notes != null && quotation.notes!.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          SalesDetailsSectionLabel(l10n.additionalNotes),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? scheme.surfaceContainerLow : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
            child: Text(
              quotation.notes!,
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                color: isDark ? scheme.onSurface : AppColors.onSurface,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
