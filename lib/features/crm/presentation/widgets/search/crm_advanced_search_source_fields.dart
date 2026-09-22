import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_advanced_filters.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_source_channel.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_source_filter.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/search/crm_advanced_search_field_deco.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/search/crm_advanced_search_fields.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmAdvancedSearchSourceFields extends StatelessWidget {
  const CrmAdvancedSearchSourceFields({
    super.key,
    required this.source,
    required this.campaignName,
    required this.campaignChannel,
    required this.outsideChannel,
    required this.onCampaignNameChanged,
    required this.onCampaignChannelChanged,
    required this.onOutsideChannelChanged,
  });

  final LeadSourceFilter? source;
  final String? campaignName;
  final LeadSourceChannel? campaignChannel;
  final LeadSourceChannel? outsideChannel;
  final ValueChanged<String?> onCampaignNameChanged;
  final ValueChanged<LeadSourceChannel?> onCampaignChannelChanged;
  final ValueChanged<LeadSourceChannel?> onOutsideChannelChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fieldDeco = (String hint) =>
        crmAdvancedSearchFieldDeco(hint: hint, scheme: scheme, isDark: isDark);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (source == LeadSourceFilter.campaign) ...[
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
                      value: campaignName,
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
                        ...LeadAdvancedFilters.campaignNames.map(
                          (name) => DropdownMenuItem(
                            value: name,
                            child: Text(
                              name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: onCampaignNameChanged,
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
                    CrmAdvancedSearchSourceDropdown<LeadSourceChannel?>(
                      value: campaignChannel,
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
                        ...LeadSourceChannel.values.map(
                          (channel) => DropdownMenuItem(
                            value: channel,
                            child: Text(
                              crmAdvancedSearchChannelLabel(channel, l10n),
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
        if (source == LeadSourceFilter.outside) ...[
          const SizedBox(height: 12),
          CrmAdvancedSearchFieldLabel(l10n.crmChannelsOutCampaign),
          CrmAdvancedSearchSourceDropdown<LeadSourceChannel?>(
            value: outsideChannel,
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
              ...LeadSourceChannel.values.map(
                (channel) => DropdownMenuItem(
                  value: channel,
                  child: Text(
                    crmAdvancedSearchChannelLabel(channel, l10n),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
            onChanged: onOutsideChannelChanged,
          ),
        ],
      ],
    );
  }
}
