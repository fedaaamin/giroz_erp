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
    this.label = '',
    this.amount = 0,
    this.valueLabel = '',
  });

  /// closedWin | negotiation | lead | qualify — or API stage id
  final String id;
  final double percent;
  final double amount;
  final String valueLabel;
  final int colorValue;
  final String label;

  String get displayLabel => label.isNotEmpty ? label : id;

  String get displayValue =>
      valueLabel.isNotEmpty ? valueLabel : amount.toStringAsFixed(0);

  @override
  List<Object?> get props =>
      [id, percent, amount, valueLabel, colorValue, label];
}

class CrmCampaign extends Equatable {
  const CrmCampaign({
    required this.id,
    required this.percent,
    required this.startColor,
    required this.endColor,
    required this.labelColor,
    this.label = '',
    this.campaignName = '',
  });

  /// CampaignChannelId from API — or mock id
  final String id;
  final double percent;
  final int startColor;
  final int endColor;
  final int labelColor;
  final String label;
  final String campaignName;

  String get displayLabel => label.isNotEmpty ? label : id;

  String get tooltipLabel =>
      campaignName.isNotEmpty ? campaignName : displayLabel;

  @override
  List<Object?> get props =>
      [id, percent, startColor, endColor, labelColor, label, campaignName];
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
