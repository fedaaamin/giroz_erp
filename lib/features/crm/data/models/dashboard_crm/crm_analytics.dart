import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

import 'crm_campaign_dashboard.dart';
import 'crm_kpi_metric.dart';
import 'crm_revenue_win_ratio.dart';
import 'crm_sales_stage.dart';

class CrmAnalytics extends Equatable {
  const CrmAnalytics({
    required this.kpis,
    required this.successRatePercent,
    required this.salesStages,
    required this.campaigns,
    required this.revenueWinRatio,
  });

  final List<CrmKpiMetric> kpis;
  final double successRatePercent;
  final List<CrmSalesStage> salesStages;
  final List<CrmCampaign> campaigns;
  final CrmRevenueWinRatio revenueWinRatio;

  factory CrmAnalytics.fromJson(Map<String, dynamic> json) {
    final amountTargeted = jsonNumber(jsonAt(json, 'TotalTargetedAmount'));
    final closedAmount = jsonNumber(jsonAt(json, 'TotalClosedAmount'));
    final totalOpenAmount = jsonNumber(jsonAt(json, 'TotalOpenAmount'));
    final amountCloseRate = jsonNumber(jsonAt(json, 'AmountCloseRate'));
    final allStages = jsonMaps(
      jsonAt(json, 'AllStages'),
    ).map(StageRow.fromJson).toList();
    final closedWinLose = jsonMaps(
      jsonAt(json, 'ClosedWin_Lose'),
    ).map(ClosedRow.fromJson).toList();
    final campaignChannels = jsonMaps(
      jsonAt(json, 'CampaignChannels'),
    ).map(ChannelRow.fromJson).toList();

    var winAmount = 0.0;
    var loseAmount = 0.0;
    for (final row in closedWinLose) {
      if (row.isClosedWinStage) {
        winAmount += row.value;
      } else if (row.isClosedLoseStage) {
        loseAmount += row.value;
      }
    }
    final winTotal = winAmount + loseAmount;
    final winRatio = winTotal <= 0
        ? amountCloseRate
        : (winAmount / winTotal) * 100;

    return CrmAnalytics(
      kpis: [
        CrmKpiMetric(id: 'targeted', value: compactAmount(amountTargeted)),
        CrmKpiMetric(id: 'closed', value: compactAmount(closedAmount)),
        CrmKpiMetric(id: 'pipeline', value: compactAmount(totalOpenAmount)),
        CrmKpiMetric(
          id: 'rate',
          value: '${amountCloseRate.toStringAsFixed(3)}%',
        ),
      ],
      successRatePercent: amountCloseRate,
      salesStages: mapStages(allStages),
      campaigns: mapCampaigns(campaignChannels),
      revenueWinRatio: CrmRevenueWinRatio(
        percent: winRatio,
        dealsWon: compactAmount(winAmount),
        dealsLost: compactAmount(loseAmount),
      ),
    );
  }

  @override
  List<Object?> get props => [
    kpis,
    successRatePercent,
    salesStages,
    campaigns,
    revenueWinRatio,
  ];
}

String compactAmount(double value) {
  final abs = value.abs();
  final sign = value < 0 ? '-' : '';
  if (abs >= 1000000) return '$sign${(abs / 1000000).toStringAsFixed(3)}M';
  if (abs >= 1000) return '$sign${(abs / 1000).toStringAsFixed(3)}K';
  if (abs == abs.roundToDouble()) return '$sign${abs.toStringAsFixed(3)}';
  return '$sign${abs.toStringAsFixed(3)}';
}
