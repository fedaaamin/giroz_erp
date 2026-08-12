import 'package:giroz_erp/features/sales/data/datasources/local_datasource.dart';
import 'package:giroz_erp/features/sales/domain/entities/delivery.dart';
import 'package:giroz_erp/features/sales/domain/entities/quotation.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_dashboard.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_return.dart';
import 'package:giroz_erp/features/sales/domain/repositories/sales_repository.dart';

class SalesRepositoryImpl implements SalesRepository {
  SalesRepositoryImpl(this._local);

  final SalesLocalDataSource _local;

  @override
  Future<SalesDashboard> getDashboard() => _local.getDashboard();

  @override
  Future<List<Quotation>> getQuotations() => _local.getQuotations();

  @override
  Future<Quotation> addQuotation(Quotation quotation) =>
      _local.addQuotation(quotation);

  @override
  Future<Quotation> updateQuotation(Quotation quotation) =>
      _local.updateQuotation(quotation);

  @override
  Future<List<SalesOrder>> getOrders() => _local.getOrders();

  @override
  Future<SalesOrder> addOrder(SalesOrder order) => _local.addOrder(order);

  @override
  Future<SalesOrder> updateOrder(SalesOrder order) =>
      _local.updateOrder(order);

  @override
  Future<List<Delivery>> getDeliveries() => _local.getDeliveries();

  @override
  Future<Delivery> addDelivery(Delivery delivery) =>
      _local.addDelivery(delivery);

  @override
  Future<Delivery> updateDelivery(Delivery delivery) =>
      _local.updateDelivery(delivery);

  @override
  Future<List<SalesReturn>> getReturns() => _local.getReturns();

  @override
  Future<SalesReturn> addReturn(SalesReturn salesReturn) =>
      _local.addReturn(salesReturn);

  @override
  Future<SalesReturn> updateReturn(SalesReturn salesReturn) =>
      _local.updateReturn(salesReturn);
}
