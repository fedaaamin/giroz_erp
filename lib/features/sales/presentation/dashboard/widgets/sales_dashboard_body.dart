import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/sales/presentation/dashboard/cubit/sales_analytics_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/dashboard/cubit/sales_analytics_state.dart';
import 'package:giroz_erp/features/sales/presentation/dashboard/widgets/sales_net_performance_card.dart';

import 'package:giroz_erp/features/sales/presentation/dashboard/widgets/sales_performance_rankings.dart';
import 'package:giroz_erp/features/sales/presentation/dashboard/widgets/sales_status_bar_chart.dart';

import 'package:giroz_erp/features/sales/presentation/dashboard/widgets/sales_top_customers_section.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SalesDashboardBody extends StatelessWidget {
  const SalesDashboardBody({super.key, required this.state});

  final SalesAnalyticsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (state.isLoading && state.dashboard == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.dashboard == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(state.errorMessage ?? l10n.errorGeneric),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.read<SalesAnalyticsCubit>().load(),
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }

    final dash = state.dashboard!;
    final cubit = context.read<SalesAnalyticsCubit>();

    return RefreshIndicator(
      onRefresh: cubit.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          SalesNetPerformanceCard(
            totalSales: dash.totalSales,
            returnsAmount: dash.returnsAmount,
            netRevenue: dash.netRevenue,
          ),
          const SizedBox(height: 16),
          SalesStatusBarChart(
            title: l10n.quotationsByStatus,
            bars: dash.quotationBars,
            favoriteType: DashboardWidgetType.salesQuotationsByStatus,
          ),
          const SizedBox(height: 16),
          SalesStatusBarChart(
            title: l10n.salesOrdersByStatus,
            bars: dash.orderBars,
            favoriteType: DashboardWidgetType.salesOrdersByStatus,
          ),
          const SizedBox(height: 16),
          SalesTopCustomersSection(
            customers: state.filteredTopCustomers,
            onViewAll: () => cubit.setBottomNavIndex(1),
          ),
          const SizedBox(height: 16),
          SalesPerformanceRankings(
            entries: state.activeRankings,
            mode: state.rankingMode,
            expanded: state.rankingsExpanded,
            onModeChanged: cubit.setRankingMode,
            onShowMore: cubit.toggleRankingsExpanded,
          ),
        ],
      ),
    );
  }
}
