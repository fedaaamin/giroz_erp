import 'package:giroz_erp/features/sales/ui/widgets/delivery/delivery_details/delivery_details_view_state.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/delivery.dart';

class DeliveryDetailsView extends StatefulWidget {
  const DeliveryDetailsView({
    super.key,
    required this.delivery,
    this.onHome,
  });

  final Delivery delivery;
  final VoidCallback? onHome;

  @override
  State<DeliveryDetailsView> createState() => DeliveryDetailsViewState();
}
