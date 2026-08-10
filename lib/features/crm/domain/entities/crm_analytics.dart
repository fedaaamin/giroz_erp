import 'package:equatable/equatable.dart';

enum CrmTrendDirection { up, down, stable }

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

  @override
  List<Object?> get props => [
        kpis,
        successRatePercent,
        salesStages,
        campaigns,
        revenueWinRatio,
      ];
}

class CrmKpiMetric extends Equatable {
  const CrmKpiMetric({
    required this.id,
    required this.value,
    required this.trendLabel,
    required this.trend,
  });

  /// targeted | closed | pipeline | rate
  final String id;
  final String value;
  final String trendLabel;
  final CrmTrendDirection trend;

  @override
  List<Object?> get props => [id, value, trendLabel, trend];
}

class CrmSalesStage extends Equatable {
  const CrmSalesStage({
    required this.id,
    required this.percent,
    required this.colorValue,
  });

  /// closedWin | negotiation | lead | qualify
  final String id;
  final double percent;
  final int colorValue;

  @override
  List<Object?> get props => [id, percent, colorValue];
}

class CrmCampaign extends Equatable {
  const CrmCampaign({
    required this.id,
    required this.percent,
    required this.startColor,
    required this.endColor,
    required this.labelColor,
  });

  /// instagram | facebook | outbound
  final String id;
  final double percent;
  final int startColor;
  final int endColor;
  final int labelColor;

  @override
  List<Object?> get props => [id, percent, startColor, endColor, labelColor];
}

class CrmRevenueWinRatio extends Equatable {
  const CrmRevenueWinRatio({
    required this.percent,
    required this.dealsWon,
    required this.dealsLost,
  });

  final double percent;
  final String dealsWon;
  final String dealsLost;

  @override
  List<Object?> get props => [percent, dealsWon, dealsLost];
}
