import 'package:giroz_erp/features/sales/data/models/return/returnable_delivery_item.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/add_return/returnable_item_editor.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AddReturnItemsStep extends StatelessWidget {
  const AddReturnItemsStep({
    super.key,
    required this.items,
    required this.quantityControllers,
    required this.noteControllers,
    required this.loading,
    required this.error,
  });

  final List<ReturnableDeliveryItem> items;
  final Map<String, TextEditingController> quantityControllers;
  final Map<String, TextEditingController> noteControllers;
  final bool loading;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (loading) return const LinearProgressIndicator();
    if (error != null) {
      return Text(
        error!,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      );
    }
    if (items.isEmpty) return Text(l10n.noItemsAddedYet);

    return Column(
      children: [
        for (final item in items) ...[
          ReturnableItemEditor(
            item: item,
            quantityController: quantityControllers[item.deliveryItemId]!,
            noteController: noteControllers[item.deliveryItemId]!,
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
