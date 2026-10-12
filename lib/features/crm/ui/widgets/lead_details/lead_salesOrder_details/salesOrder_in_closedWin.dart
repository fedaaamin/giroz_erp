import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details_item.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';

import '../../../../data/models/lookups/crm_pipeline_stageLookup.dart';
import 'customer_salesOrder_info.dart';
import 'lead_overview_sales_orders.dart';

/// Sales orders from closed-won leads for this customer (deduped).
List<CustomerSalesOrderRow> closedWinSalesOrdersForCustomer(
    List<LeadDetailsItem> customerLeads,
    Map<String, CrmPipelineStageLookUp> stageById,
    ) {
  final rows = <CustomerSalesOrderRow>[];
  final seenIds = <String>{};
  for (final item in customerLeads) {
    final stage = stageById[item.pipelineStatusId]?.stage;
    if (stage != LeadStage.closedWon) continue;
    for (final order in item.salesOrders) {
      final key = order.id.isNotEmpty ? order.id : order.number;
      if (key.isEmpty || !seenIds.add(key)) continue;
      rows.add(
        CustomerSalesOrderRow(
          order: order,
          leadTitle: item.title,
          leadNumber: item.number,
        ),
      );
    }
  }
  return rows;
}