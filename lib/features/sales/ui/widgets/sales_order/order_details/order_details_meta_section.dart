import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_field_cell.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_panel_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class OrderDetailsMetaSection extends StatelessWidget {
  const OrderDetailsMetaSection({
    super.key,
    required this.order,
    required this.currencyLabel,
  });

  final SalesOrder order;
  final String currencyLabel;

  bool _hasText(String? value) => value != null && value.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    final fields = <({IconData icon, String label, String value})>[
      (
        icon: Icons.payments_outlined,
        label: l10n.currencyLabel,
        value: currencyLabel,
      ),
      (
        icon: Icons.credit_card_outlined,
        label: l10n.paymentTerms,
        value: order.paymentTerms ?? '—',
      ),
      (
        icon: Icons.badge_outlined,
        label: l10n.salesPerson,
        value: order.salesRep ?? '—',
      ),
      if (_hasText(order.quotationNumber))
        (
          icon: Icons.description_outlined,
          label: l10n.quotation,
          value: order.quotationNumber!,
        ),
    ];

    final rows = <Widget>[];
    for (var i = 0; i < fields.length; i += 2) {
      final left = fields[i];
      final hasRight = i + 1 < fields.length;
      final isLastPair = i + 2 >= fields.length;
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: isLastPair ? 0 : 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: QuotationDetailsFieldCell(
                  icon: left.icon,
                  label: left.label,
                  value: left.value,
                ),
              ),
              if (hasRight) ...[
                Container(
                  width: 1,
                  height: 36,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  color: scheme.outlineVariant.withValues(alpha: 0.35),
                ),
                Expanded(
                  child: QuotationDetailsFieldCell(
                    icon: fields[i + 1].icon,
                    label: fields[i + 1].label,
                    value: fields[i + 1].value,
                  ),
                ),
              ] else
                const Expanded(child: SizedBox.shrink()),
            ],
          ),
        ),
      );
    }

    return QuotationDetailsPanelCard(
      title: l10n.orderDetails,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    );
  }
}
