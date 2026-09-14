import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_advanced_filters.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_source_channel.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_source_filter.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/search/crm_advanced_search_fields.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class CrmAdvancedSearchForm extends StatelessWidget {
  const CrmAdvancedSearchForm({
    super.key,
    required this.searchCtrl,
    required this.salesPerson,
    required this.customer,
    required this.source,
    required this.campaignName,
    required this.campaignChannel,
    required this.outsideChannel,
    required this.fromDate,
    required this.toDate,
    required this.salesPersons,
    required this.customers,
    required this.onSalesPersonChanged,
    required this.onCustomerChanged,
    required this.onSourceChanged,
    required this.onCampaignNameChanged,
    required this.onCampaignChannelChanged,
    required this.onOutsideChannelChanged,
    required this.onPickFrom,
    required this.onPickTo,
  });

  final TextEditingController searchCtrl;
  final String? salesPerson;
  final String? customer;
  final LeadSourceFilter? source;
  final String? campaignName;
  final LeadSourceChannel? campaignChannel;
  final LeadSourceChannel? outsideChannel;
  final DateTime? fromDate;
  final DateTime? toDate;
  final List<String> salesPersons;
  final List<String> customers;
  final ValueChanged<String?> onSalesPersonChanged;
  final ValueChanged<String?> onCustomerChanged;
  final ValueChanged<LeadSourceFilter?> onSourceChanged;
  final ValueChanged<String?> onCampaignNameChanged;
  final ValueChanged<LeadSourceChannel?> onCampaignChannelChanged;
  final ValueChanged<LeadSourceChannel?> onOutsideChannelChanged;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;

  String _channelLabel(LeadSourceChannel channel, AppLocalizations l10n) =>
      switch (channel) {
        LeadSourceChannel.insta => l10n.crmChannelInsta,
        LeadSourceChannel.calls => l10n.crmChannelCalls,
        LeadSourceChannel.linkedin => l10n.crmChannelLinkedIn,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFmt = DateFormat.yMMMd();

    InputDecoration fieldDeco(String hint) => InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: isDark ? scheme.surfaceContainerLowest : Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        );

    String sourceLabel(LeadSourceFilter filter) => switch (filter) {
          LeadSourceFilter.campaign => l10n.crmSourceCampaign,
          LeadSourceFilter.outside => l10n.crmSourceOutside,
          LeadSourceFilter.other => l10n.crmSourceOther,
        };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        CrmAdvancedSearchFieldLabel(l10n.crmSearchLabel),
        TextField(
          controller: searchCtrl,
          textInputAction: TextInputAction.next,
          decoration: fieldDeco(l10n.crmSearchHint).copyWith(
            suffixIcon: const Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 12),
        CrmAdvancedSearchFieldLabel(l10n.crmSalesPersons),
        DropdownButtonFormField<String?>(
          initialValue: salesPerson,
          isExpanded: true,
          decoration: fieldDeco(l10n.crmSelectSalesPerson),
          items: [
            DropdownMenuItem(
              value: null,
              child: Text(
                l10n.crmSelectSalesPerson,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ...salesPersons.map(
              (person) => DropdownMenuItem(
                value: person,
                child: Text(
                  person,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          onChanged: onSalesPersonChanged,
        ),
        const SizedBox(height: 12),
        CrmAdvancedSearchFieldLabel(l10n.crmCustomer),
        DropdownButtonFormField<String?>(
          initialValue: customer,
          isExpanded: true,
          decoration: fieldDeco(l10n.crmSelectCustomer),
          items: [
            DropdownMenuItem(
              value: null,
              child: Text(
                l10n.crmSelectCustomer,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ...customers.map(
              (c) => DropdownMenuItem(
                value: c,
                child: Text(
                  c,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          onChanged: onCustomerChanged,
        ),
        const SizedBox(height: 12),
        CrmAdvancedSearchFieldLabel(l10n.crmSource),
        CrmAdvancedSearchSourceDropdown<LeadSourceFilter?>(
          value: source,
          scheme: scheme,
          isDark: isDark,
          decoration: fieldDeco(l10n.crmSelectSource),
          hint: l10n.crmSelectSource,
          items: [
            DropdownMenuItem(
              value: null,
              child: Text(
                l10n.crmSelectSource,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ...LeadSourceFilter.values.map(
              (filter) => DropdownMenuItem(
                value: filter,
                child: Text(
                  sourceLabel(filter),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          onChanged: onSourceChanged,
        ),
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
                              _channelLabel(channel, l10n),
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
                    _channelLabel(channel, l10n),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
            onChanged: onOutsideChannelChanged,
          ),
        ],
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CrmAdvancedSearchFieldLabel(l10n.crmFromDate),
                  CrmAdvancedSearchDateField(
                    value: fromDate == null ? null : dateFmt.format(fromDate!),
                    hint: l10n.crmFromDateHint,
                    fieldDeco: fieldDeco,
                    onTap: onPickFrom,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CrmAdvancedSearchFieldLabel(l10n.crmToDate),
                  CrmAdvancedSearchDateField(
                    value: toDate == null ? null : dateFmt.format(toDate!),
                    hint: l10n.crmToDateHint,
                    fieldDeco: fieldDeco,
                    onTap: onPickTo,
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
