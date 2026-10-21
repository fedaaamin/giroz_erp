import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/analytics/sales_analytics_view_state.dart';

class SalesAnalyticsView extends StatefulWidget {
  const SalesAnalyticsView({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<SalesAnalyticsView> createState() => SalesAnalyticsViewState();
}
