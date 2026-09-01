import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/orders_cubit.dart';
import 'package:giroz_erp/core/di/injection_container.dart';

Future<SalesOrder> createSalesOrderFromClosedWonLead(Lead lead) async {
  final timestamp = DateTime.now().millisecondsSinceEpoch;
  final id = 'so_$timestamp';
  final suffix = (timestamp % 10000).toString().padLeft(4, '0');
  final amount = lead.value > 0 ? lead.value : 1.0;
  final customer = lead.company.trim().isNotEmpty ? lead.company : lead.name;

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
