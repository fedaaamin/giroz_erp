import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/sales_dashboard_filters.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/sales_filter_dialog_state.dart';

Future<SalesDashboardFilters?> showSalesFilterDialog({
  required BuildContext context,
  required SalesDashboardFilters initial,
}) {
  return showModalBottomSheet<SalesDashboardFilters>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) => SalesFilterSheet(initial: initial),
  );
}

class SalesFilterSheet extends StatefulWidget {
  const SalesFilterSheet({super.key, required this.initial});

  final SalesDashboardFilters initial;

  @override
  State<SalesFilterSheet> createState() => SalesFilterSheetState();
}
