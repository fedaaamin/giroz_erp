import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/presentation/dashboard/pages/sales_analytics_page.dart';

/// Compatibility redirect — Sales hub now opens [SalesAnalyticsPage].
class SalesHubPage extends StatelessWidget {
  const SalesHubPage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return SalesAnalyticsPage(onBack: onBack);
  }
}
