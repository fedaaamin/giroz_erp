import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/deliveries_search_filters.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/deliveries_search_sheet_state.dart';

Future<DeliveriesSearchFilters?> showDeliveriesSearchSheet({
  required BuildContext context,
  required DeliveriesSearchFilters initial,
}) {
  return showModalBottomSheet<DeliveriesSearchFilters>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => DeliveriesSearchSheet(initial: initial),
  );
}

class DeliveriesSearchSheet extends StatefulWidget {
  const DeliveriesSearchSheet({super.key, required this.initial});

  final DeliveriesSearchFilters initial;

  @override
  State<DeliveriesSearchSheet> createState() => DeliveriesSearchSheetState();
}
