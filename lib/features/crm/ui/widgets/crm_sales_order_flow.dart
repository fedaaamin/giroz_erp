import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/claims/crm_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_cubit.dart';

Future<SalesOrder> createSalesOrderFromClosedWonLead(LeadCard card) async {
  if (!CrmClaimAccess.canCreateSalesOrder(sl<ClaimsCubit>().state)) {
    throw const ApiException(message: 'Missing claim to create sales order');
  }

  final timestamp = DateTime.now().millisecondsSinceEpoch;
  final id = 'so_$timestamp';
  final suffix = (timestamp % 10000).toString().padLeft(4, '0');
  final amount = card.targetAmount > 0 ? card.targetAmount : 1.0;
  final customer = card.displayCustomerName;
  final quotation = card.quotationNumber.trim();

  final order = SalesOrder(
    id: id,
    number: 'SO-$suffix',
    customerName: customer,
    amount: amount,
    status: 'Confirmed',
    orderDate: DateTime.now(),
    quotationNumber: quotation.isEmpty ? null : quotation,
    currency: 'EGP',
    salesRep: card.assignedUserName.trim().isEmpty
        ? 'Admin'
        : card.assignedUserName.trim(),
    paymentTerms: 'Net 30',
    notes: 'Auto-created from Closed Won lead ${card.id}',
    lineItems: [
      SalesOrderLineItem(
        name: 'Closed Won Deal',
        quantity: 1.0,
        unit: 'EA',
        unitPrice: amount,
      ),
    ],
    taxPercent: 0,
    shippingFee: 0,
  );

  final cubit = sl<OrdersCubit>();
  await cubit.add(order);
  return order;
}
