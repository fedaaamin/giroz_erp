import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_cubit.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_state.dart';
import 'package:giroz_erp/features/crm/ui/widgets/dashboard/campaign_performance.dart';
import 'package:giroz_erp/features/crm/ui/widgets/dashboard/kpi_card_grid.dart';
import 'package:giroz_erp/features/crm/ui/widgets/dashboard/revenue_win_ratio_card.dart';
import 'package:giroz_erp/features/crm/ui/widgets/dashboard/sales_stages_chart.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmAnalyticsBody extends StatelessWidget {
  const CrmAnalyticsBody({super.key, required this.state});

  final CrmState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (state.analytics == null && !state.isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(state.errorMessage ?? l10n.errorGeneric),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.read<CrmCubit>().load(),
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }

    final analytics = state.analytics;
    return AppPullRefresh(
      onRefresh: () => context.read<CrmCubit>().load(),
      refreshing: state.isLoading,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          if (analytics != null) ...[
            KpiCardGrid(kpis: analytics.kpis),
            const SizedBox(height: 20),
            SalesStagesChart(
              successRatePercent: analytics.successRatePercent,
              stages: analytics.salesStages,
            ),
            const SizedBox(height: 20),
            CampaignPerformance(campaigns: analytics.campaigns),
            const SizedBox(height: 20),
            RevenueWinRatioCard(ratio: analytics.revenueWinRatio),
          ],
        ],
      ),
    );
  }
}
