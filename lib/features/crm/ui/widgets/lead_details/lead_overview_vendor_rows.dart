import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_info_widgets.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadOverviewVendorRows extends StatelessWidget {
  const LeadOverviewVendorRows({super.key, required this.lead});

  final Lead lead;

  @override
  Widget build(BuildContext context) {
    final name = lead.vendorName.trim();
    final phone = lead.vendorPhone.trim();
    if (name.isEmpty && phone.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        if (name.isNotEmpty) ...[
          const SizedBox(height: 14),
          LeadInfoRow(
            icon: Icons.storefront_outlined,
            label: l10n.crmVendor,
            value: name,
          ),
        ],
        if (phone.isNotEmpty) ...[
          const SizedBox(height: 14),
          LeadInfoRow(
            icon: Icons.phone_outlined,
            label: l10n.crmVendorPhone,
            value: phone,
          ),
        ],
      ],
    );
  }
}
