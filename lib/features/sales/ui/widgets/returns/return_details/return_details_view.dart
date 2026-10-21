import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/return/sales_return.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/return_details_view_state.dart';

class ReturnDetailsView extends StatefulWidget {
  const ReturnDetailsView({
    super.key,
    required this.salesReturn,
    this.onHome,
    this.onReturnUpdated,
  });

  final SalesReturn salesReturn;
  final VoidCallback? onHome;
  final ValueChanged<SalesReturn>? onReturnUpdated;

  @override
  State<ReturnDetailsView> createState() => ReturnDetailsViewState();
}
