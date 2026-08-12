import 'package:giroz_erp/features/sales/domain/entities/delivery.dart';
import 'package:giroz_erp/features/sales/domain/entities/quotation.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_dashboard.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_return.dart';

abstract class SalesRepository {
  Future<SalesDashboard> getDashboard();

  Future<List<Quotation>> getQuotations();
  Future<Quotation> addQuotation(Quotation quotation);
  Future<Quotation> updateQuotation(Quotation quotation);

  Future<List<SalesOrder>> getOrders();
  Future<SalesOrder> addOrder(SalesOrder order);
  Future<SalesOrder> updateOrder(SalesOrder order);

  Future<List<Delivery>> getDeliveries();
  Future<Delivery> addDelivery(Delivery delivery);
  Future<Delivery> updateDelivery(Delivery delivery);

  Future<List<SalesReturn>> getReturns();
  Future<SalesReturn> addReturn(SalesReturn salesReturn);
  Future<SalesReturn> updateReturn(SalesReturn salesReturn);
}
