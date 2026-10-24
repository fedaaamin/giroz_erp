import 'package:giroz_erp/features/sales/data/models/return/return_line_item.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/line_item/return_line_item_edit.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_actions_row.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_field_decoration.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_sheet_handle.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_quantity_text.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<ReturnLineItemEdit?> showReturnLineItemEditSheet(
  BuildContext context, {
  required ReturnLineItem item,
}) {
  return showModalBottomSheet<ReturnLineItemEdit>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ReturnLineItemEditSheet(item: item),
  );
}

class ReturnLineItemEditSheet extends StatefulWidget {
  const ReturnLineItemEditSheet({super.key, required this.item});

  final ReturnLineItem item;

  @override
  State<ReturnLineItemEditSheet> createState() =>
      _ReturnLineItemEditSheetState();
}

class _ReturnLineItemEditSheetState extends State<ReturnLineItemEditSheet> {
  late final TextEditingController _quantityController;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(
      text: returnQuantityText(widget.item.quantity),
    );
    _noteController = TextEditingController(text: widget.item.issueNote ?? '');
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final quantity = double.tryParse(_quantityController.text.trim());
    if (quantity == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.quantityTooHigh)));
      return;
    }
    Navigator.pop(
      context,
      ReturnLineItemEdit(
        quantity: quantity,
        issueNote: _noteController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Material(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          children: [
            const SalesSheetHandle(),
            const SizedBox(height: 14),
            Text(
              widget.item.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _quantityController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              decoration: salesFieldDecoration(
                context,
                hint: l10n.returnedQuantity,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: salesFieldDecoration(context, hint: l10n.issueNote),
            ),
            const SizedBox(height: 24),
            SalesActionsRow(
              primaryLabel: l10n.saveReturn,
              secondaryLabel: l10n.discard,
              onPrimary: _save,
              onSecondary: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
