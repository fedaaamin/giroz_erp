import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/deliverable_order_item.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/delivery/deliverable_item_card.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/delivery/deliverable_shipment_status.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SendToDeliveryItems extends StatelessWidget {
  const SendToDeliveryItems({
    super.key,
    required this.items,
    required this.quantities,
    required this.shipmentStatusId,
    required this.onShipmentStatus,
    required this.onCreate,
  });

  final List<DeliverableOrderItem> items;
  final List<TextEditingController> quantities;
  final int shipmentStatusId;
  final ValueChanged<int> onShipmentStatus;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 360),
          child: ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(0, 4, 8, 8),
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 28),
            itemBuilder: (context, index) {
              return DeliverableItemCard(
                item: items[index],
                controller: quantities[index],
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        DeliverableShipmentStatus(
          statusId: shipmentStatusId,
          onChanged: onShipmentStatus,
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton(
            onPressed: onCreate,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              shape: const StadiumBorder(),
            ),
            child: Text(
              l10n.createDelivery,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
