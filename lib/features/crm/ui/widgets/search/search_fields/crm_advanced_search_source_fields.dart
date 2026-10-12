import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_campaign_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/CrmLookupModel.dart';
import 'package:giroz_erp/features/crm/data/models/lead_filtter/lead_source_lookup.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/search_fields_style/crm_search_field_style.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/search_fields_style/crm_dropDown_field.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/search_fields_style/label_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmAdvancedSearchSourceFields extends StatelessWidget {
  const CrmAdvancedSearchSourceFields({
    super.key,
    required this.sourceId,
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

  final String? sourceId;
  final String? campaignId;
  final String? campaignChannelId;
  final List<CrmCampaignLookup> campaigns;
  final ValueChanged<String?> onCampaignIdChanged;
  final ValueChanged<String?> onCampaignChannelChanged;
  final String? outsideChannelId;
  final List<CrmLookupModel> outsideChannels;
  final ValueChanged<String?> onOutsideChannelChanged;
  final TextEditingController fromOtherCtrl;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    InputDecoration fieldDeco(String hint) =>
        crmSearchFieldStyle(hint: hint, scheme: scheme, isDark: isDark);

    if (LeadSourceLookup.isOther(sourceId)) {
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

    if (LeadSourceLookup.isOutside(sourceId)) {
      final selectedId = outsideChannels.any((item) => item.id == outsideChannelId)
          ? outsideChannelId
          : null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          CrmAdvancedSearchFieldLabel(l10n.crmSelectChannel),
          CrmSearchSourceDropdown<String?>(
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
        ? const <CrmLookupModel>[]
        : selected.first.channels;

    if (!LeadSourceLookup.isCampaign(sourceId)) {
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
                  CrmSearchSourceDropdown<String?>(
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
                  CrmSearchSourceDropdown<String?>(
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
