import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details_item.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_history_sales_order.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_pipeline_stageLookup.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_card/lead_details_info_widgets.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_salesOrder_details/salesOrder_in_closedWin.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

import '../../lead_value_row.dart';

class LeadOverviewSalesOrders extends StatelessWidget {
  const LeadOverviewSalesOrders({
    super.key,
    required this.sameCustomerLeads,
    required this.stageById,
  });

  final List<LeadDetailsItem> sameCustomerLeads;
  final Map<String, CrmPipelineStageLookUp> stageById;

  @override
  Widget build(BuildContext context) {
    final rows = closedWinSalesOrdersForCustomer(
      sameCustomerLeads,
      stageById,
    );
    if (rows.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: LeadInfoCard(
        title: l10n.crmSalesOrders,
        children: [
          for (final row in rows)
            LeadKeyValueRow(
              label: row.orderLabel,
              value: row.leadLabel,
            ),
        ],
      ),
    );
  }
}




