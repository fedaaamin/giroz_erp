import 'package:giroz_erp/features/sales/domain/entities/delivery.dart';
import 'package:giroz_erp/features/sales/domain/entities/quotation.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_dashboard.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_return.dart';
import 'package:giroz_erp/features/sales/domain/repositories/sales_repository.dart';

class GetSalesDashboard {
  const GetSalesDashboard(this._repository);
  final SalesRepository _repository;
  Future<SalesDashboard> call() => _repository.getDashboard();
}

class GetQuotations {
  const GetQuotations(this._repository);
  final SalesRepository _repository;
  Future<List<Quotation>> call() => _repository.getQuotations();
}

class AddQuotation {
  const AddQuotation(this._repository);
  final SalesRepository _repository;
  Future<Quotation> call(Quotation quotation) =>
      _repository.addQuotation(quotation);
}

class UpdateQuotation {
  const UpdateQuotation(this._repository);
  final SalesRepository _repository;
  Future<Quotation> call(Quotation quotation) =>
      _repository.updateQuotation(quotation);
}

class GetOrders {
  const GetOrders(this._repository);
  final SalesRepository _repository;
  Future<List<SalesOrder>> call() => _repository.getOrders();
}

class AddOrder {
  const AddOrder(this._repository);
  final SalesRepository _repository;
  Future<SalesOrder> call(SalesOrder order) => _repository.addOrder(order);
}

class UpdateOrder {
  const UpdateOrder(this._repository);
  final SalesRepository _repository;
  Future<SalesOrder> call(SalesOrder order) => _repository.updateOrder(order);
}

class GetDeliveries {
  const GetDeliveries(this._repository);
  final SalesRepository _repository;
  Future<List<Delivery>> call() => _repository.getDeliveries();
}

class AddDelivery {
  const AddDelivery(this._repository);
  final SalesRepository _repository;
  Future<Delivery> call(Delivery delivery) =>
      _repository.addDelivery(delivery);
}

class UpdateDelivery {
  const UpdateDelivery(this._repository);
  final SalesRepository _repository;
  Future<Delivery> call(Delivery delivery) =>
      _repository.updateDelivery(delivery);
}

class GetReturns {
  const GetReturns(this._repository);
  final SalesRepository _repository;
  Future<List<SalesReturn>> call() => _repository.getReturns();
}

class AddReturn {
  const AddReturn(this._repository);
  final SalesRepository _repository;
  Future<SalesReturn> call(SalesReturn salesReturn) =>
      _repository.addReturn(salesReturn);
}

class UpdateReturn {
  const UpdateReturn(this._repository);
  final SalesRepository _repository;
  Future<SalesReturn> call(SalesReturn salesReturn) =>
      _repository.updateReturn(salesReturn);
}
