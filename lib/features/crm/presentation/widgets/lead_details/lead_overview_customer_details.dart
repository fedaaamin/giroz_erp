import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/lead_details_info_widgets.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class LeadOverviewCustomerDetails extends StatelessWidget {
  const LeadOverviewCustomerDetails({
    super.key,
    required this.lead,
    required this.sameCustomerLeads,
  });

  final Lead lead;
  final List<Lead> sameCustomerLeads;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phone = lead.phone.trim().isEmpty ? '+20 —' : lead.phone;
    final amountFmt = NumberFormat('#,##0.00', 'en');
    final totalValue = sameCustomerLeads.fold<double>(0, (s, e) => s + e.value);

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
          icon: Icons.mail_outline_rounded,
          label: l10n.crmEmailAddress,
          value: lead.email,
          valueColor: AppColors.secondary,
          underline: true,
        ),
        const SizedBox(height: 14),
        LeadInfoRow(
          icon: Icons.phone_iphone_rounded,
          label: l10n.crmPrimaryMobile,
          value: phone,
        ),
        const SizedBox(height: 14),
        LeadInfoRow(
          icon: Icons.location_on_outlined,
          label: l10n.crmBusinessAddress,
          value: l10n.crmDefaultAddress,
        ),
        const SizedBox(height: 14),
        LeadKeyValueRow(
          label: l10n.crmCustomerLeadsCount,
          value: '${sameCustomerLeads.length}',
        ),
        LeadKeyValueRow(
          label: l10n.crmCustomerPipelineValue,
          value: '${amountFmt.format(totalValue)} EGP',
        ),
      ],
    );
  }
}
