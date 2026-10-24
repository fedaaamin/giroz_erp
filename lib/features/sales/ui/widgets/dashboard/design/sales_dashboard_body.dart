import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/sales/logic/cubit/sales_analytics_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/sales_analytics_state.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/sales_net_performance_card.dart';

import 'package:giroz_erp/features/sales/ui/widgets/dashboard/sales_performance_rankings.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/sales_status_bar_chart.dart';

import 'package:giroz_erp/features/sales/ui/widgets/dashboard/sales_top_customers_section.dart';
import 'package:giroz_erp/features/settings/data/models/dashboard_widget_type.dart';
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

    return AppPullRefresh(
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
            periodLabel: state.filters.datePresetLabel,
            presetKey: state.filters.datePresetKey,
            fromDate: state.filters.fromDate,
            toDate: state.filters.toDate,
            favoriteType: DashboardWidgetType.salesQuotationsByStatus,
          ),
          const SizedBox(height: 16),
          SalesStatusBarChart(
            title: l10n.salesOrdersByStatus,
            bars: dash.orderBars,
            periodLabel: state.filters.datePresetLabel,
            presetKey: state.filters.datePresetKey,
            fromDate: state.filters.fromDate,
            toDate: state.filters.toDate,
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
