import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_details_field_deco.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_customer_section.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_dates_row.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_header.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_meta_section.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_money_card.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_notes_card.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_line_item_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationDetailsBody extends StatelessWidget {
  const QuotationDetailsBody({
    super.key,
    required this.quotation,
    required this.showAllItems,
    required this.onToggleItems,
  });

  final Quotation quotation;
  final bool showAllItems;
  final VoidCallback onToggleItems;

  static const int _collapsedItemCount = 3;

  bool _hasText(String? value) => value != null && value.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final items = quotation.lineItems;
    final visibleCount = (!showAllItems && items.length > _collapsedItemCount)
        ? _collapsedItemCount
        : items.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      children: [
        QuotationDetailsHeader(quotation: quotation),
        const SizedBox(height: 12),
        QuotationDetailsDatesRow(quotation: quotation),
        const SizedBox(height: 16),
        QuotationDetailsCustomerSection(quotation: quotation),
        const SizedBox(height: 14),
        QuotationDetailsMetaSection(
          quotation: quotation,
          currencyLabel: quotation.currency,
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: SalesDetailsSectionLabel(
                '${l10n.lineItems} (${items.length})',
              ),
            ),
            if (items.length > _collapsedItemCount)
              TextButton(
                onPressed: onToggleItems,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.secondary,
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                child: Text(
                  showAllItems ? l10n.showLess : l10n.viewAll,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              l10n.noItemsAddedYet,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          )
        else
          ...List.generate(visibleCount, (i) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: QuotationLineItemCard(
                index: i + 1,
                item: items[i],
                currency: quotation.currency,
              ),
            );
          }),
        if (_hasText(quotation.notes)) ...[
          const SizedBox(height: 10),
          SalesDetailsSectionLabel(l10n.additionalNotes),
          const SizedBox(height: 10),
          QuotationDetailsNotesCard(notes: quotation.notes!),
        ],
        const SizedBox(height: 14),
        QuotationDetailsMoneyCard(quotation: quotation),
      ],
    );
  }
}
