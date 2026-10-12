import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/CrmLookupModel.dart';

/// `LeadSourceLookUp` ids map to API `FromSource` / `sourceId` (1/2/3).
abstract final class LeadSourceLookup {
  static const campaignId = '1';
  static const outsideId = '2';
  static const otherId = '3';

  static const fallback = <CrmLookupModel>[
    CrmLookupModel(id: campaignId, name: 'Campaign'),
    CrmLookupModel(id: outsideId, name: 'Outside'),
    CrmLookupModel(id: otherId, name: 'Other'),
  ];

  static List<CrmLookupModel> options(List<CrmLookupModel> fromApi) {
    if (fromApi.isNotEmpty) return fromApi;
    return fallback;
  }

  static String? idFromFromSource(int fromSource) {
    if (fromSource <= 0) return campaignId;
    return '$fromSource';
  }

  static int toFromSource(String? id) {
    final parsed = int.tryParse((id ?? '').trim());
    if (parsed == null || parsed <= 0) return 0;
    return parsed;
  }

  static bool isCampaign(String? id) => _sameId(id, campaignId);

  static bool isOutside(String? id) => _sameId(id, outsideId);

  static bool isOther(String? id) => _sameId(id, otherId);

  static bool needsCampaignLookups(String? id) =>
      isCampaign(id) || isOutside(id);

  /// Client-side card filter when API already got `sourceId`.
  static bool matchesCard(String sourceId, LeadCard card) {
    if (isCampaign(sourceId)) {
      return card.campaignName.trim().isNotEmpty ||
          card.campaignChannelName.trim().isNotEmpty ||
          _looksCampaign(card.fromSourceName) ||
          _looksCampaign(card.source);
    }
    if (isOutside(sourceId)) {
      return card.channelName.trim().isNotEmpty ||
          _looksOutside(card.fromSourceName) ||
          _looksOutside(card.source);
    }
    if (isOther(sourceId)) {
      return !_looksCampaign(card.source) && !_looksOutside(card.source);
    }
    return true;
  }

  static bool _sameId(String? left, String right) =>
      (left ?? '').trim() == right;

  static bool _looksCampaign(String raw) {
    final source = raw.trim().toLowerCase();
    if (source.isEmpty) return false;
    return source.contains('campaign') ||
        source.contains('organic') ||
        source.contains('referral') ||
        source.contains('linkedin') ||
        source.contains('website') ||
        source.contains('search') ||
        source.contains('event') ||
        source.contains('expo') ||
        source.contains('social') ||
        source.contains('facebook') ||
        source.contains('instagram');
  }

  static bool _looksOutside(String raw) {
    final source = raw.trim().toLowerCase();
    if (source.isEmpty) return false;
    return source.contains('outside') ||
        source.contains('direct') ||
        source.contains('outbound') ||
        source.contains('cold') ||
        source.contains('manual');
  }
}
