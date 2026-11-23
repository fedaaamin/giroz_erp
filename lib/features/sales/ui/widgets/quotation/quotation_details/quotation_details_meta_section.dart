import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_field_cell.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_panel_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationDetailsMetaSection extends StatelessWidget {
  const QuotationDetailsMetaSection({
    super.key,
    required this.quotation,
    required this.currencyLabel,
  });

  final Quotation quotation;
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
        value: quotation.paymentTerm ?? '—',
      ),
      if (_hasText(quotation.paymentMethodName))
        (
          icon: Icons.account_balance_wallet_outlined,
          label: l10n.paymentMethod,
          value: quotation.paymentMethodName!,
        ),
      (
        icon: Icons.badge_outlined,
        label: l10n.associatedBy,
        value: quotation.associatedBy ?? '—',
      ),
      (
        icon: Icons.play_lesson_outlined,
        label: l10n.lead,
        value: quotation.leadId.toString(),
      ),
    ];

    final rows = <Widget>[];
    for (var i = 0; i < fields.length; i += 2) {
      final left = fields[i];
      final hasRight = i + 1 < fields.length;
      final isLastPair = i + 2 >= fields.length;
      final hasSalesOrder = _hasText(quotation.salesOrderNumber);
      rows.add(
        Padding(
          padding: EdgeInsets.only(
            bottom: (!isLastPair || hasSalesOrder) ? 12 : 0,
          ),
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

    if (_hasText(quotation.salesOrderNumber)) {
      rows.add(
        QuotationDetailsFieldCell(
          icon: Icons.receipt_long_outlined,
          label: l10n.salesOrderNumber,
          value: quotation.salesOrderNumber!,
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
