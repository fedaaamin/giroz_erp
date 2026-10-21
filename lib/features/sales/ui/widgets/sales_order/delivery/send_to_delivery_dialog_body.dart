import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/deliverable_order_item.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/delivery/send_to_delivery_items.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SendToDeliveryDialogBody extends StatelessWidget {
  const SendToDeliveryDialogBody({
    super.key,
    required this.loading,
    required this.error,
    required this.items,
    required this.quantities,
    required this.shipmentStatusId,
    required this.onShipmentStatus,
    required this.onCreate,
  });

  final bool loading;
  final String? error;
  final List<DeliverableOrderItem> items;
  final List<TextEditingController> quantities;
  final int shipmentStatusId;
  final ValueChanged<int> onShipmentStatus;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 36),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
        child: Text(error!),
      );
    }
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
        child: Text(l10n.noDeliverableItems),
      );
    }
    return SendToDeliveryItems(
      items: items,
      quantities: quantities,
      shipmentStatusId: shipmentStatusId,
      onShipmentStatus: onShipmentStatus,
      onCreate: onCreate,
    );
  }
}
