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

  factory CrmAnalytics.fromJson(Map<String, dynamic> json) =>
      CrmAnalyticsJson.fromJson(json);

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

/// `GET /api/lead-dashboard/all` → the analytics the dashboard already shows.
extension CrmAnalyticsJson on CrmAnalytics {
  static CrmAnalytics fromJson(Map<String, dynamic> json) {
    final payload = _dashboardPayload(json);
    final channels = _maps(_field(payload, 'CampaignChannels'));
    final amountTargeted = _numberAt(payload, 'AmountTargeted');
    final closedAmount = _numberAt(payload, 'ClosedAmount');
    final totalOpenAmount = _numberAt(payload, 'TotalOpenAmount');
    final amountCloseRate = _asPercent(_numberAt(payload, 'AmountCloseRate'));
    final allStages = _maps(
      _field(payload, 'AllStages'),
    ).map(_StageRow.fromJson).toList();
    final closedWinLose = _maps(
      _field(payload, 'ClosedWin_Lose'),
    ).map(_ClosedRow.fromJson).toList();
    final campaignChannels =
        (channels.isNotEmpty
                ? channels
                : _maps(_field(payload, 'Campaigns')))
            .map(_ChannelRow.fromJson)
            .toList();

    var winAmount = 0.0;
    var loseAmount = 0.0;
    var winCount = 0.0;
    var loseCount = 0.0;
    for (final row in closedWinLose) {
      if (row.isClosedWinStage) {
        winAmount += row.value;
        winCount += row.count;
      } else if (row.isClosedLoseStage) {
        loseAmount += row.value;
        loseCount += row.count;
      }
    }
    final winTotal = winAmount + loseAmount;
    final winRatio = winTotal <= 0
        ? amountCloseRate
        : (winAmount / winTotal) * 100;

    return CrmAnalytics(
      kpis: [
        CrmKpiMetric(
          id: 'targeted',
          value: _compactAmount(amountTargeted),
          trendLabel: '',
          trend: CrmTrendDirection.stable,
        ),
        CrmKpiMetric(
          id: 'closed',
          value: _compactAmount(closedAmount),
          trendLabel: '',
          trend: CrmTrendDirection.stable,
        ),
        CrmKpiMetric(
          id: 'pipeline',
          value: _compactAmount(totalOpenAmount),
          trendLabel: '',
          trend: CrmTrendDirection.stable,
        ),
        CrmKpiMetric(
          id: 'rate',
          value: '${amountCloseRate.toStringAsFixed(1)}%',
          trendLabel: '',
          trend: CrmTrendDirection.stable,
        ),
      ],
      successRatePercent: amountCloseRate,
      salesStages: _mapStages(allStages),
      campaigns: _mapCampaigns(campaignChannels),
      revenueWinRatio: CrmRevenueWinRatio(
        percent: winRatio,
        dealsWon: _compactAmount(winAmount > 0 ? winAmount : winCount),
        dealsLost: _compactAmount(loseAmount > 0 ? loseAmount : loseCount),
      ),
    );
  }
}

class _StageRow {
  const _StageRow({
    required this.id,
    required this.stageName,
    required this.value,
  });

  final String id;
  final String stageName;
  final double value;

  factory _StageRow.fromJson(Map<String, dynamic> json) {
    return _StageRow(
      id: _text(_field(json, 'Id') ?? json['StageId']),
      stageName: _text(_field(json, 'StageName')),
      value: _number(_field(json, 'Value')),
    );
  }
}

class _ClosedRow {
  const _ClosedRow({
    required this.value,
    required this.count,
    required this.isClosedWinStage,
    required this.isClosedLoseStage,
  });

  final double value;
  final double count;
  final bool isClosedWinStage;
  final bool isClosedLoseStage;

  factory _ClosedRow.fromJson(Map<String, dynamic> json) {
    return _ClosedRow(
      value: _number(_field(json, 'Value')),
      count: _number(_field(json, 'Count')),
      isClosedWinStage: _flag(_field(json, 'IsClosedWinStage')),
      isClosedLoseStage: _flag(_field(json, 'IsClosedLoseStage')),
    );
  }
}

class _ChannelRow {
  const _ChannelRow({
    required this.id,
    required this.channelName,
    required this.campaignName,
    required this.value,
    required this.percent,
  });

  final String id;
  final String channelName;
  final String campaignName;
  final double value;
  final double? percent;

  factory _ChannelRow.fromJson(Map<String, dynamic> json) {
    final rawPercent = _field(json, 'Percentage') ?? _field(json, 'Percent');
    return _ChannelRow(
      id: _text(_field(json, 'CampaignChannelId')),
      channelName: _text(_field(json, 'CampaignChannelName')),
      campaignName: _text(_field(json, 'CampaignName')),
      value: _number(_field(json, 'Value')),
      percent: rawPercent == null ? null : _asPercent(_number(rawPercent)),
    );
  }
}

const _stageColors = <int>[
  0xFFF4C7A5,
  0xFFF3A6B8,
  0xFF1E4E8C,
  0xFF7EB8C9,
  0xFFE8A87C,
  0xFF6B8E6B,
  0xFFC4A4D4,
];

const _campaignColors = <int>[
  0xFFD81B60,
  0xFF0058BE,
  0xFF009668,
  0xFFF57C00,
];

List<CrmSalesStage> _mapStages(List<_StageRow> rows) {
  final maxValue = rows.fold<double>(0, (m, r) => r.value > m ? r.value : m);
  return [
    for (var i = 0; i < rows.length; i++)
      CrmSalesStage(
        id: rows[i].id.isEmpty ? 'stage_$i' : rows[i].id,
        label: rows[i].stageName,
        amount: rows[i].value,
        valueLabel: _compactAmount(rows[i].value),
        percent: maxValue <= 0 ? 0 : (rows[i].value / maxValue) * 100,
        colorValue: _stageColors[i % _stageColors.length],
      ),
  ];
}

List<CrmCampaign> _mapCampaigns(List<_ChannelRow> rows) {
  final maxValue = rows.fold<double>(0, (m, r) => r.value > m ? r.value : m);
  return [
    for (var i = 0; i < rows.length; i++)
      CrmCampaign(
        id: rows[i].id.isEmpty ? 'campaign_$i' : rows[i].id,
        label: rows[i].channelName,
        campaignName: rows[i].campaignName,
        percent:
            rows[i].percent ??
            (maxValue <= 0 ? 0 : (rows[i].value / maxValue) * 100),
        startColor: _campaignColors[i % _campaignColors.length],
        endColor: _campaignColors[i % _campaignColors.length],
        labelColor: _campaignColors[i % _campaignColors.length],
      ),
  ];
}

Map<String, dynamic> _dashboardPayload(Map<String, dynamic> json) {
  if (_hasDashboardFields(json)) return json;
  final data = json['Data'];
  if (data is Map) {
    final nested = Map<String, dynamic>.from(data);
    if (_hasDashboardFields(nested)) return nested;
  }
  final result = json['Result'];
  if (result is Map) {
    final nested = Map<String, dynamic>.from(result);
    if (_hasDashboardFields(nested)) return nested;
  }
  final summary = json['Summary'];
  if (summary is Map) {
    return {...json, ...Map<String, dynamic>.from(summary)};
  }
  return json;
}

bool _hasDashboardFields(Map<String, dynamic> json) {
  return json.containsKey('AmountTargeted') ||
      json.containsKey('amountTargeted') ||
      json.containsKey('AllStages') ||
      json.containsKey('allStages') ||
      json.containsKey('CampaignChannels') ||
      json.containsKey('campaignChannels') ||
      json.containsKey('TotalOpenAmount') ||
      json.containsKey('totalOpenAmount');
}

Object? _field(Map<String, dynamic> json, String key) {
  if (json.containsKey(key)) return json[key];
  if (key.isEmpty) return null;
  final camel = '${key[0].toLowerCase()}${key.substring(1)}';
  if (json.containsKey(camel)) return json[camel];
  final summary = json['Summary'] ?? json['summary'];
  if (summary is Map) {
    final map = Map<String, dynamic>.from(summary);
    if (map.containsKey(key)) return map[key];
    if (map.containsKey(camel)) return map[camel];
  }
  return null;
}

List<Map<String, dynamic>> _maps(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map) Map<String, dynamic>.from(item),
  ];
}

double _numberAt(Map<String, dynamic> json, String key) {
  return _number(_field(json, key));
}

double _number(Object? raw) {
  if (raw is num) return raw.toDouble();
  return double.tryParse(raw?.toString() ?? '') ?? 0;
}

String _text(Object? raw) => raw?.toString().trim() ?? '';

bool _flag(Object? raw) {
  if (raw is bool) return raw;
  final text = raw?.toString().toLowerCase();
  return text == 'true' || text == '1';
}

double _asPercent(double value) => value.abs() <= 1 ? value * 100 : value;

String _compactAmount(double value) {
  final abs = value.abs();
  final sign = value < 0 ? '-' : '';
  if (abs >= 1000000) return '$sign${(abs / 1000000).toStringAsFixed(2)}M';
  if (abs >= 1000) return '$sign${(abs / 1000).toStringAsFixed(1)}K';
  if (abs == abs.roundToDouble()) return '$sign${abs.toStringAsFixed(0)}';
  return '$sign${abs.toStringAsFixed(2)}';
}
