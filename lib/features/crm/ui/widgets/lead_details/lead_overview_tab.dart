import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_overview_customer_details.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_overview_sales_orders.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_overview_same_customer_leads.dart';

export 'package:giroz_erp/features/crm/ui/widgets/lead_details/customer_lead_detail_card.dart';

class LeadOverviewTab extends StatelessWidget {
  const LeadOverviewTab({
    super.key,
    required this.lead,
    required this.sameCustomerLeads,
    required this.customerClosedAmount,
    required this.onOpenLead,
    required this.showAllCustomerLeadDetails,
  });

  final Lead lead;
  final List<Lead> sameCustomerLeads;
  final double customerClosedAmount;
  final ValueChanged<Lead> onOpenLead;
  final bool showAllCustomerLeadDetails;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        LeadOverviewCustomerDetails(
          lead: lead,
          sameCustomerLeads: sameCustomerLeads,
          customerClosedAmount: customerClosedAmount,
        ),
        LeadOverviewSalesOrders(lead: lead),
        if (showAllCustomerLeadDetails) ...[
          const SizedBox(height: 14),
          LeadOverviewSameCustomerLeads(
            lead: lead,
            sameCustomerLeads: sameCustomerLeads,
            onOpenLead: onOpenLead,
            showAllCustomerLeadDetails: true,
          ),
        ],
      ],
    );
  }
}
