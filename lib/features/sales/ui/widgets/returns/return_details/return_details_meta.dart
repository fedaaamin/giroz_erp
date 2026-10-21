import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/return/sales_return.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_field_cell.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_panel_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ReturnDetailsMeta extends StatelessWidget {
  const ReturnDetailsMeta({super.key, required this.salesReturn});

  final SalesReturn salesReturn;

  String _textOrDash(String? value) {
    final text = value?.trim();
    if (text == null || text.isEmpty) return '—';
    return text;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final deliveryNumber = salesReturn.deliveryNumber.trim();
    final fields = <({IconData icon, String label, String value})>[
      (
        icon: Icons.receipt_long_outlined,
        label: l10n.deliveryNumber,
        value: deliveryNumber.isEmpty ? '—' : deliveryNumber,
      ),
      (
        icon: Icons.badge_outlined,
        label: l10n.associatedBy,
        value: _textOrDash(salesReturn.associatedBy),
      ),
      (
        icon: Icons.notes_outlined,
        label: l10n.reason,
        value: _textOrDash(salesReturn.reason),
      ),
    ];

    final rows = <Widget>[];
    for (var index = 0; index < fields.length; index += 2) {
      final left = fields[index];
      final hasRight = index + 1 < fields.length;
      final isLastPair = index + 2 >= fields.length;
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
                    icon: fields[index + 1].icon,
                    label: fields[index + 1].label,
                    value: fields[index + 1].value,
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
      title: l10n.returnDetails,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    );
  }
}
