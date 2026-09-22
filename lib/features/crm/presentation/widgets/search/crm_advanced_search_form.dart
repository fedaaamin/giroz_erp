import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_source_channel.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_source_filter.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/search/crm_advanced_search_core_fields.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/search/crm_advanced_search_date_fields.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/search/crm_advanced_search_source_fields.dart';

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
          campaignName: campaignName,
          campaignChannel: campaignChannel,
          outsideChannel: outsideChannel,
          onCampaignNameChanged: onCampaignNameChanged,
          onCampaignChannelChanged: onCampaignChannelChanged,
          onOutsideChannelChanged: onOutsideChannelChanged,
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
