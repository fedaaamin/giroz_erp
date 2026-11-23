import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details_item.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_card/lead_details_info_widgets.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../lead_value_row.dart';
import '../lead_info_row.dart';

class LeadOverviewCustomerDetails extends StatelessWidget {
  const LeadOverviewCustomerDetails({
    super.key,
    required this.item,
    required this.isClosed,
    required this.sameCustomerLeads,
    required this.customerClosedAmount,
  });

  final LeadDetailsItem item;
  final bool isClosed;
  final List<LeadDetailsItem> sameCustomerLeads;
  final double customerClosedAmount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phone = item.customerPhone.trim().isEmpty
        ? '+20 —'
        : item.customerPhone;
    final amountFmt = NumberFormat('#,##0.00', 'en');

    return LeadInfoCard(
      title: l10n.crmCustomerDetails,
      children: [
        LeadInfoRow(
          icon: Icons.business_rounded,
          label: l10n.crmCompanyName,
          value: item.companyName,
        ),
        const SizedBox(height: 14),
        LeadInfoRow(
          icon: Icons.phone_iphone_rounded,
          label: l10n.crmPrimaryMobile,
          value: phone,
        ),
        const SizedBox(height: 14),
        LeadKeyValueRow(
          label: l10n.crmCustomerLeadsCount,
          value: '${sameCustomerLeads.length}',
        ),
        if (isClosed)
          LeadKeyValueRow(
            label: 'Total Customer Amount',
            value: '${amountFmt.format(customerClosedAmount)} EGP',
          ),
      ],
    );
  }
}
