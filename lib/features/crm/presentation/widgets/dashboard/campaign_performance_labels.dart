import 'package:giroz_erp/l10n/app_localizations.dart';

String campaignPerformanceLabel(AppLocalizations l10n, String id) {
  return switch (id) {
    'instagram' => l10n.crmCampaignInstagram,
    'facebook' => l10n.crmCampaignFacebook,
    'outbound' => l10n.crmCampaignOutbound,
    _ => id,
  };
}

String campaignPerformanceShortLabel(AppLocalizations l10n, String id) {
  return switch (id) {
    'instagram' => 'Instagram',
    'facebook' => 'Facebook',
    'outbound' => 'Outbound',
    _ => id,
  };
}
