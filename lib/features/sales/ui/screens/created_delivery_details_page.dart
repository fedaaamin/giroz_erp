import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/delivery.dart';
import 'package:giroz_erp/features/sales/logic/cubit/deliveries_cubit.dart';
import 'package:giroz_erp/features/sales/ui/screens/created_delivery_details_page_state.dart';

class CreatedDeliveryDetailsPage extends StatefulWidget {
  const CreatedDeliveryDetailsPage({
    super.key,
    required this.delivery,
    this.cubit,
  });

  final Delivery delivery;
  final DeliveriesCubit? cubit;

  @override
  State<CreatedDeliveryDetailsPage> createState() =>
      CreatedDeliveryDetailsPageState();
}
