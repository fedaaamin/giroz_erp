import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/crm_campaign_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/crm_named_option.dart';
import 'package:giroz_erp/features/crm/data/models/lead_source_filter.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/crm_advanced_search_field_deco.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/crm_advanced_search_fields.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmAdvancedSearchSourceFields extends StatelessWidget {
  const CrmAdvancedSearchSourceFields({
    super.key,
    required this.source,
    required this.campaignId,
    required this.campaignChannelId,
    required this.campaigns,
    required this.onCampaignIdChanged,
    required this.onCampaignChannelChanged,
    required this.outsideChannelId,
    required this.outsideChannels,
    required this.onOutsideChannelChanged,
    required this.fromOtherCtrl,
  });

  final LeadSourceFilter? source;
  final String? campaignId;
  final String? campaignChannelId;
  final List<CrmCampaignLookup> campaigns;
  final ValueChanged<String?> onCampaignIdChanged;
  final ValueChanged<String?> onCampaignChannelChanged;
  final String? outsideChannelId;
  final List<CrmNamedOption> outsideChannels;
  final ValueChanged<String?> onOutsideChannelChanged;
  final TextEditingController fromOtherCtrl;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    InputDecoration fieldDeco(String hint) =>
        crmAdvancedSearchFieldDeco(hint: hint, scheme: scheme, isDark: isDark);

    if (source == LeadSourceFilter.other) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          CrmAdvancedSearchFieldLabel(l10n.crmSourceOther),
          TextField(
            controller: fromOtherCtrl,
            decoration: fieldDeco(l10n.crmNotesHint),
            textInputAction: TextInputAction.done,
          ),
        ],
      );
    }

    if (source == LeadSourceFilter.outside) {
      final selectedId = outsideChannels.any((item) => item.id == outsideChannelId)
          ? outsideChannelId
          : null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          CrmAdvancedSearchFieldLabel(l10n.crmSelectChannel),
          CrmAdvancedSearchSourceDropdown<String?>(
            value: selectedId,
            scheme: scheme,
            isDark: isDark,
            decoration: fieldDeco(l10n.pleaseSelect),
            hint: l10n.pleaseSelect,
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(
                  l10n.pleaseSelect,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ...outsideChannels.map(
                (item) => DropdownMenuItem(
                  value: item.id,
                  child: Text(
                    item.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
            onChanged: onOutsideChannelChanged,
          ),
        ],
      );
    }

    final selected = campaigns.where((e) => e.id == campaignId);
    final channels = selected.isEmpty
        ? const <CrmNamedOption>[]
        : selected.first.channels;

    if (source != LeadSourceFilter.campaign) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CrmAdvancedSearchFieldLabel(l10n.crmSourceCampaign),
                  CrmAdvancedSearchSourceDropdown<String?>(
                    value: campaignId,
                    scheme: scheme,
                    isDark: isDark,
                    decoration: fieldDeco(l10n.pleaseSelect),
                    hint: l10n.pleaseSelect,
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(
                          l10n.pleaseSelect,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      ...campaigns.map(
                        (item) => DropdownMenuItem(
                          value: item.id,
                          child: Text(
                            item.title,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: onCampaignIdChanged,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CrmAdvancedSearchFieldLabel(l10n.crmCampaignChannel),
                  CrmAdvancedSearchSourceDropdown<String?>(
                    value: campaignChannelId,
                    scheme: scheme,
                    isDark: isDark,
                    decoration: fieldDeco(l10n.pleaseSelect),
                    hint: l10n.pleaseSelect,
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(
                          l10n.pleaseSelect,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      ...channels.map(
                        (item) => DropdownMenuItem(
                          value: item.id,
                          child: Text(
                            item.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: onCampaignChannelChanged,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
