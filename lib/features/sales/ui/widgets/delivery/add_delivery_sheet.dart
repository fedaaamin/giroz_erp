import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/delivery.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/add_delivery_sheet_state.dart';

Future<Delivery?> showAddDeliverySheet(BuildContext context) {
  return showModalBottomSheet<Delivery>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => const AddDeliverySheet(),
  );
}

class AddDeliverySheet extends StatefulWidget {
  const AddDeliverySheet({super.key});

  @override
  State<AddDeliverySheet> createState() => AddDeliverySheetState();
}
