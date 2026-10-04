import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_info_widgets.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_overview_vendor_rows.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class LeadOverviewCustomerDetails extends StatelessWidget {
  const LeadOverviewCustomerDetails({
    super.key,
    required this.lead,
    required this.sameCustomerLeads,
    required this.customerClosedAmount,
  });

  final Lead lead;
  final List<Lead> sameCustomerLeads;
  final double customerClosedAmount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phone = lead.phone.trim().isEmpty ? '+20 —' : lead.phone;
    final showClosedTotal = lead.stage.isClosed;
    final amountFmt = NumberFormat('#,##0.00', 'en');

    return LeadInfoCard(
      title: l10n.crmCustomerDetails,
      children: [
        LeadInfoRow(
          icon: Icons.business_rounded,
          label: l10n.crmCompanyName,
          value: lead.company,
        ),
        const SizedBox(height: 14),
        LeadInfoRow(
          icon: Icons.phone_iphone_rounded,
          label: l10n.crmPrimaryMobile,
          value: phone,
        ),
        LeadOverviewVendorRows(lead: lead),
        const SizedBox(height: 14),
        LeadInfoRow(
          icon: Icons.location_on_outlined,
          label: l10n.crmBusinessAddress,
          value: '—',
        ),
        const SizedBox(height: 14),
        LeadKeyValueRow(
          label: l10n.crmCustomerLeadsCount,
          value: '${sameCustomerLeads.length}',
        ),
        if (showClosedTotal)
          LeadKeyValueRow(
            label: 'Total Customer Amount',
            value: '${amountFmt.format(customerClosedAmount)} EGP',
          ),
      ],
    );
  }
}
