import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/delivery.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/created_details/created_delivery_details_body_state.dart';


class CreatedDeliveryDetailsBody extends StatefulWidget {
  const CreatedDeliveryDetailsBody({
    super.key,
    required this.delivery,
    this.onEditDeliveryDate,
  });

  final Delivery delivery;
  final VoidCallback? onEditDeliveryDate;

  @override
  State<CreatedDeliveryDetailsBody> createState() =>
      CreatedDeliveryDetailsBodyState();
}
