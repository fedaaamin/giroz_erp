import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/crm/data/models/crm_named_option.dart';

class CrmCampaignLookup extends Equatable {
  const CrmCampaignLookup({
    required this.id,
    required this.title,
    this.channels = const [],
  });

  final String id;
  final String title;
  final List<CrmNamedOption> channels;

  factory CrmCampaignLookup.fromJson(Map<String, dynamic> json) {
    return CrmCampaignLookup(
      id: jsonText(jsonAt(json, 'Id')),
      title: jsonText(jsonAt(json, 'Title')),
      channels: [
        for (final row in jsonMaps(jsonAt(json, 'CampaignChannels')))
          CrmNamedOption(
            id: jsonText(jsonAt(row, 'Id')),
            name: jsonText(
              jsonAt(row, 'ChannelName') ?? jsonAt(row, 'Title'),
            ),
          ),
      ],
    );
  }

  @override
  List<Object?> get props => [id, title, channels];
}
