import 'package:giroz_erp/features/sales/data/models/return/returnable_delivery_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_field_decoration.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_quantity_text.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ReturnableItemEditor extends StatelessWidget {
  const ReturnableItemEditor({
    super.key,
    required this.item,
    required this.quantityController,
    required this.noteController,
  });

  final ReturnableDeliveryItem item;
  final TextEditingController quantityController;
  final TextEditingController noteController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final maxText = returnQuantityText(item.maxReturnableQuantity);
    final unit = item.unitMeasureName.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          item.itemDisplayName,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          unit.isEmpty
              ? l10n.maxReturnable(maxText)
              : '${l10n.maxReturnable(maxText)} $unit',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: quantityController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          decoration: salesFieldDecoration(context, hint: l10n.quantity),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: noteController,
          decoration: salesFieldDecoration(context, hint: l10n.issueNote),
        ),
      ],
    );
  }
}
