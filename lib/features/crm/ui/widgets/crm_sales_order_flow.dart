import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/claims/crm_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_cubit.dart';

Future<SalesOrder> createSalesOrderFromClosedWonLead(Lead lead) async {
  if (!CrmClaimAccess.canCreateSalesOrder(sl<ClaimsCubit>().state)) {
    throw const ApiException(message: 'Missing claim to create sales order');
  }

  final timestamp = DateTime.now().millisecondsSinceEpoch;
  final id = 'so_$timestamp';
  final suffix = (timestamp % 10000).toString().padLeft(4, '0');
  final amount = lead.value > 0 ? lead.value : 1.0;
  final customer = lead.displayCustomerName;

  final order = SalesOrder(
    id: id,
    number: 'SO-$suffix',
    customerName: customer,
    amount: amount,
    status: 'Confirmed',
    orderDate: DateTime.now(),
    quotationNumber: lead.quotationNumber,
    currency: 'EGP',
    salesRep: lead.owner.trim().isEmpty ? 'Admin' : lead.owner.trim(),
    paymentTerms: 'Net 30',
    notes: 'Auto-created from Closed Won lead ${lead.id}',
    lineItems: [
      SalesOrderLineItem(
        name: 'Closed Won Deal',
        quantity: 1,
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
