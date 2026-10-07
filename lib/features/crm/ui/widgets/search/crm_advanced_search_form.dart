import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/crm_campaign_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/crm_named_option.dart';
import 'package:giroz_erp/features/crm/data/models/lead_source_filter.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/crm_advanced_search_core_fields.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/crm_advanced_search_date_fields.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/crm_advanced_search_source_fields.dart';

class CrmAdvancedSearchForm extends StatelessWidget {
  const CrmAdvancedSearchForm({
    super.key,
    required this.searchCtrl,
    required this.salesPerson,
    required this.customer,
    required this.source,
    required this.campaignName,
    required this.campaignChannelId,
    required this.campaigns,
    required this.outsideChannelId,
    required this.outsideChannels,
    required this.fromOtherCtrl,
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
  final String? campaignChannelId;
  final List<CrmCampaignLookup> campaigns;
  final String? outsideChannelId;
  final List<CrmNamedOption> outsideChannels;
  final TextEditingController fromOtherCtrl;
  final DateTime? fromDate;
  final DateTime? toDate;
  final List<CrmNamedOption> salesPersons;
  final List<CrmNamedOption> customers;
  final ValueChanged<String?> onSalesPersonChanged;
  final ValueChanged<String?> onCustomerChanged;
  final ValueChanged<LeadSourceFilter?> onSourceChanged;
  final ValueChanged<String?> onCampaignNameChanged;
  final ValueChanged<String?> onCampaignChannelChanged;
  final ValueChanged<String?> onOutsideChannelChanged;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        CrmAdvancedSearchCoreFields(
          searchCtrl: searchCtrl,
          salesPerson: salesPerson,
          customer: customer,
          source: source,
          salesPersons: salesPersons,
          customers: customers,
          onSalesPersonChanged: onSalesPersonChanged,
          onCustomerChanged: onCustomerChanged,
          onSourceChanged: onSourceChanged,
        ),
        CrmAdvancedSearchSourceFields(
          source: source,
          campaignId: campaignName,
          campaignChannelId: campaignChannelId,
          campaigns: campaigns,
          onCampaignIdChanged: onCampaignNameChanged,
          onCampaignChannelChanged: onCampaignChannelChanged,
          outsideChannelId: outsideChannelId,
          outsideChannels: outsideChannels,
          onOutsideChannelChanged: onOutsideChannelChanged,
          fromOtherCtrl: fromOtherCtrl,
        ),
        const SizedBox(height: 12),
        CrmAdvancedSearchDateFields(
          fromDate: fromDate,
          toDate: toDate,
          onPickFrom: onPickFrom,
          onPickTo: onPickTo,
        ),
      ],
    );
  }
}
