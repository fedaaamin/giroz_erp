import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_info_widgets.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadOverviewSalesOrders extends StatelessWidget {
  const LeadOverviewSalesOrders({super.key, required this.lead});

  final Lead lead;

  @override
  Widget build(BuildContext context) {
    if (lead.salesOrders.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: LeadInfoCard(
        title: l10n.crmSalesOrders,
        children: [
          for (final order in lead.salesOrders)
            LeadKeyValueRow(
              label: order.number.isEmpty ? order.id : order.number,
              value: order.title.isEmpty ? '—' : order.title,
            ),
        ],
      ),
    );
  }
}
