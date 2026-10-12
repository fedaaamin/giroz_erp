import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details_item.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_pipeline_stageLookup.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_card/lead_overview_customer_details.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_salesOrder_details/lead_overview_sales_orders.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/timeline/lead_overview_same_customer_leads.dart';

export 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_card/customer_lead_detail_card.dart';

class LeadOverviewTab extends StatelessWidget {
  const LeadOverviewTab({
    super.key,
    required this.item,
    required this.sameCustomerLeads,
    required this.isClosed,
    required this.customerClosedAmount,
    required this.stageById,
    required this.onOpenLead,
    required this.showAllCustomerLeadDetails,
  });

  final LeadDetailsItem item;
  final List<LeadDetailsItem> sameCustomerLeads;
  final bool isClosed;
  final double customerClosedAmount;
  final Map<String, CrmPipelineStageLookUp> stageById;
  final ValueChanged<LeadDetailsItem> onOpenLead;
  final bool showAllCustomerLeadDetails;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        LeadOverviewCustomerDetails(
          item: item,
          isClosed: isClosed,
          sameCustomerLeads: sameCustomerLeads,
          customerClosedAmount: customerClosedAmount,
        ),
        if (!showAllCustomerLeadDetails)
          LeadOverviewSalesOrders(
            sameCustomerLeads: sameCustomerLeads,
            stageById: stageById,
          ),
        if (showAllCustomerLeadDetails) ...[
          const SizedBox(height: 14),
          LeadOverviewSameCustomerLeads(
            item: item,
            sameCustomerLeads: sameCustomerLeads,
            stageById: stageById,
            onOpenLead: onOpenLead,
            showAllCustomerLeadDetails: true,
          ),
        ],
      ],
    );
  }
}
