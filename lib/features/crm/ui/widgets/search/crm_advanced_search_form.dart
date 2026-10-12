import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_campaign_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/CrmLookupModel.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/search_fields/crm_advanced_search_core_fields.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/search_fields/crm_advanced_search_date_fields.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/search_fields/crm_advanced_search_source_fields.dart';

class CrmAdvancedSearchForm extends StatelessWidget {
  const CrmAdvancedSearchForm({
    super.key,
    required this.searchCtrl,
    required this.salesPerson,
    required this.customer,
    required this.sourceId,
    required this.leadSources,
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
  final String? sourceId;
  final List<CrmLookupModel> leadSources;
  final String? campaignName;
  final String? campaignChannelId;
  final List<CrmCampaignLookup> campaigns;
  final String? outsideChannelId;
  final List<CrmLookupModel> outsideChannels;
  final TextEditingController fromOtherCtrl;
  final DateTime? fromDate;
  final DateTime? toDate;
  final List<CrmLookupModel> salesPersons;
  final List<CrmLookupModel> customers;
  final ValueChanged<String?> onSalesPersonChanged;
  final ValueChanged<String?> onCustomerChanged;
  final ValueChanged<String?> onSourceChanged;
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
          sourceId: sourceId,
          leadSources: leadSources,
          salesPersons: salesPersons,
          customers: customers,
          onSalesPersonChanged: onSalesPersonChanged,
          onCustomerChanged: onCustomerChanged,
          onSourceChanged: onSourceChanged,
        ),
        CrmAdvancedSearchSourceFields(
          sourceId: sourceId,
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
