import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';

class CrmAnalyticsModel extends CrmAnalytics {
  const CrmAnalyticsModel({
    required super.kpis,
    required super.successRatePercent,
    required super.salesStages,
    required super.campaigns,
    required super.revenueWinRatio,
  });

  factory CrmAnalyticsModel.mock() {
    return const CrmAnalyticsModel(
      kpis: [
        CrmKpiMetric(
          id: 'targeted',
          value: '29.02M',
          trendLabel: '+4.2%',
          trend: CrmTrendDirection.up,
        ),
        CrmKpiMetric(
          id: 'closed',
          value: '14.95M',
          trendLabel: '+1.8%',
          trend: CrmTrendDirection.up,
        ),
        CrmKpiMetric(
          id: 'pipeline',
          value: '17.57M',
          trendLabel: '-2.4%',
          trend: CrmTrendDirection.down,
        ),
        CrmKpiMetric(
          id: 'rate',
          value: '51.5%',
          trendLabel: 'stable',
          trend: CrmTrendDirection.stable,
        ),
      ],
      successRatePercent: 82,
      salesStages: [
        CrmSalesStage(id: 'closedWin', percent: 75, colorValue: 0xFFBA1A1A),
        CrmSalesStage(id: 'negotiation', percent: 62, colorValue: 0xFF0058BE),
        CrmSalesStage(id: 'lead', percent: 45, colorValue: 0xFF45464D),
        CrmSalesStage(id: 'qualify', percent: 12, colorValue: 0xFFC6C6CD),
      ],
      campaigns: [
        CrmCampaign(
          id: 'instagram',
          percent: 78,
          startColor: 0xFFF06292,
          endColor: 0xFFD81B60,
          labelColor: 0xFF2170E4,
        ),
        CrmCampaign(
          id: 'facebook',
          percent: 62,
          startColor: 0xFF42A5F5,
          endColor: 0xFF0058BE,
          labelColor: 0xFF0058BE,
        ),
        CrmCampaign(
          id: 'outbound',
          percent: 45,
          startColor: 0xFF66BB6A,
          endColor: 0xFF009668,
          labelColor: 0xFF009668,
        ),
      ],
      revenueWinRatio: CrmRevenueWinRatio(
        percent: 75,
        dealsWon: '\$3.6M',
        dealsLost: '\$1.2M',
      ),
    );
  }
}
