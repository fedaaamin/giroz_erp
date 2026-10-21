import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/delivery.dart';
import 'package:giroz_erp/features/sales/logic/cubit/deliveries_cubit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/delivery_action_buttons_state.dart';

class DeliveryActionButtons extends StatefulWidget {
  const DeliveryActionButtons({
    super.key,
    required this.delivery,
    this.cubit,
    this.pinned = false,
    this.markDeliveredOnly = false,
    this.onUpdated,
    this.onDeleted,
  });

  final Delivery delivery;
  final DeliveriesCubit? cubit;
  final bool pinned;
  final bool markDeliveredOnly;
  final ValueChanged<Delivery>? onUpdated;
  final VoidCallback? onDeleted;

  @override
  State<DeliveryActionButtons> createState() => DeliveryActionButtonsState();
}
