import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/analytics/sales_quotations_tab_state.dart';

class SalesQuotationsTab extends StatefulWidget {
  const SalesQuotationsTab({super.key, this.onHome});

  final VoidCallback? onHome;

  @override
  State<SalesQuotationsTab> createState() => SalesQuotationsTabState();
}
