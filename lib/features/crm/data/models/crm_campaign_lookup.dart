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

  /// Builds every campaign with its channels attached.
  ///
  /// The API returns two separate flat lists inside `Data`:
  /// - `CampaignsLookup`      -> { Text, Value }
  /// - `CampaignChannelsLookup` -> { Text, Value, EntityStringId }
  ///
  /// A channel belongs to a campaign when its `EntityStringId` matches
  /// the campaign's `Value`. There is no nesting in the raw JSON.
  static List<CrmCampaignLookup> listFromData(Map<String, dynamic> data) {
    final channelRows = jsonMaps(jsonAt(data, 'CampaignChannelsLookup'));

    // Group channel rows by their parent campaign id (EntityStringId).
    final channelsByCampaignId = <String, List<CrmNamedOption>>{};
    for (final row in channelRows) {
      final campaignId = jsonText(jsonAt(row, 'EntityStringId'));
      (channelsByCampaignId[campaignId] ??= []).add(
        CrmNamedOption(
          id: jsonText(jsonAt(row, 'Value')),
          name: jsonText(jsonAt(row, 'Text')),
          campaignId: campaignId,
        ),
      );
    }

    return [
      for (final row in jsonMaps(jsonAt(data, 'CampaignsLookup')))
        CrmCampaignLookup._fromRow(row, channelsByCampaignId),
    ];
  }

  factory CrmCampaignLookup._fromRow(
      Map<String, dynamic> json,
      Map<String, List<CrmNamedOption>> channelsByCampaignId,
      ) {
    final id = jsonText(jsonAt(json, 'Value'));
    return CrmCampaignLookup(
      id: id,
      title: jsonText(jsonAt(json, 'Text')),
      channels: channelsByCampaignId[id] ?? const [],
    );
  }

  /// Kept for compatibility if something still decodes a single campaign
  /// row on its own (channels will be empty since they aren't nested).
  factory CrmCampaignLookup.fromJson(Map<String, dynamic> json) {
    return CrmCampaignLookup(
      id: jsonText(jsonAt(json, 'Value')),
      title: jsonText(jsonAt(json, 'Text')),
      channels: const [],
    );
  }

  @override
  List<Object?> get props => [id, title, channels];
}