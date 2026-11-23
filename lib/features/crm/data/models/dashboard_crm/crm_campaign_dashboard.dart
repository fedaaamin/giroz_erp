import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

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
  List<Object?> get props => [
    id,
    percent,
    startColor,
    endColor,
    labelColor,
    label,
    campaignName,
  ];
}

class ChannelRow {
  const ChannelRow({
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

  factory ChannelRow.fromJson(Map<String, dynamic> json) {
    final rawPercent = jsonAt(json, 'Percentage');
    return ChannelRow(
      id: jsonText(jsonAt(json, 'CampaignChannelId')),
      channelName: jsonText(jsonAt(json, 'CampaignChannelName')),
      campaignName: jsonText(jsonAt(json, 'CampaignName')),
      value: jsonNumber(jsonAt(json, 'Value')),
      percent: rawPercent == null ? null : jsonNumber(rawPercent),
    );
  }
}

const campaignColors = <int>[0xFFD81B60, 0xFF0058BE, 0xFF009668, 0xFFF57C00];
List<CrmCampaign> mapCampaigns(List<ChannelRow> rows) {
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
        startColor: campaignColors[i % campaignColors.length],
        endColor: campaignColors[i % campaignColors.length],
        labelColor: campaignColors[i % campaignColors.length],
      ),
  ];
}
