import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/features/sales/domain/entities/delivery.dart';
import 'package:giroz_erp/features/sales/domain/entities/quotation.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_dashboard.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_return.dart';

class SalesLocalDataSource {
  SalesLocalDataSource() {
    _seed();
  }

  final List<Quotation> _quotations = [];
  final List<SalesOrder> _orders = [];
  final List<Delivery> _deliveries = [];
  final List<SalesReturn> _returns = [];

  void _seed() {
    final now = DateTime.now();
    _quotations.addAll([
      Quotation(
        id: 'q1',
        number: 'QT-1001',
        customerName: 'Al Noor Trading',
        amount: 12500,
        status: 'Draft',
        createdAt: now.subtract(const Duration(days: 2)),
        notes: 'Bulk office supplies',
      ),
      Quotation(
        id: 'q2',
        number: 'QT-1002',
        customerName: 'Gulf Tech LLC',
        amount: 48200,
        status: 'Pending',
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      Quotation(
        id: 'q3',
        number: 'QT-1003',
        customerName: 'Horizon Retail',
        amount: 8900,
        status: 'Approved',
        createdAt: now.subtract(const Duration(days: 8)),
      ),
    ]);

    _orders.addAll([
      SalesOrder(
        id: 'o1',
        number: 'SO-2001',
        customerName: 'Horizon Retail',
        amount: 8900,
        status: 'Open',
        orderDate: now.subtract(const Duration(days: 7)),
      ),
      SalesOrder(
        id: 'o2',
        number: 'SO-2002',
        customerName: 'Desert Logistics',
        amount: 22150,
        status: 'In Progress',
        orderDate: now.subtract(const Duration(days: 3)),
      ),
      SalesOrder(
        id: 'o3',
        number: 'SO-2003',
        customerName: 'Al Noor Trading',
        amount: 15600,
        status: 'Completed',
        orderDate: now.subtract(const Duration(days: 14)),
      ),
    ]);

    _deliveries.addAll([
      Delivery(
        id: 'd1',
        number: 'DL-3001',
        orderNumber: 'SO-2003',
        customerName: 'Al Noor Trading',
        status: 'Completed',
        deliveryDate: now.subtract(const Duration(days: 12)),
      ),
      Delivery(
        id: 'd2',
        number: 'DL-3002',
        orderNumber: 'SO-2002',
        customerName: 'Desert Logistics',
        status: 'In Progress',
        deliveryDate: now.add(const Duration(days: 1)),
      ),
      Delivery(
        id: 'd3',
        number: 'DL-3003',
        orderNumber: 'SO-2001',
        customerName: 'Horizon Retail',
        status: 'Pending',
        deliveryDate: now.add(const Duration(days: 3)),
      ),
    ]);

    _returns.addAll([
      SalesReturn(
        id: 'r1',
        number: 'RT-4001',
        orderNumber: 'SO-2003',
        customerName: 'Al Noor Trading',
        amount: 450,
        status: 'Pending',
        returnDate: now.subtract(const Duration(days: 1)),
        reason: 'Damaged packaging',
      ),
      SalesReturn(
        id: 'r2',
        number: 'RT-4002',
        orderNumber: 'SO-1990',
        customerName: 'Gulf Tech LLC',
        amount: 1200,
        status: 'Approved',
        returnDate: now.subtract(const Duration(days: 6)),
        reason: 'Wrong item shipped',
      ),
    ]);
  }

  Future<void> _delay() => Future<void>.delayed(AppConstants.mockLatency);

  Future<List<Quotation>> getQuotations() async {
    await _delay();
    return List.unmodifiable(_quotations);
  }

  Future<Quotation> addQuotation(Quotation quotation) async {
    await _delay();
    _quotations.insert(0, quotation);
    return quotation;
  }

  Future<Quotation> updateQuotation(Quotation quotation) async {
    await _delay();
    final index = _quotations.indexWhere((e) => e.id == quotation.id);
    if (index == -1) throw StateError('Quotation not found');
    _quotations[index] = quotation;
    return quotation;
  }

  Future<List<SalesOrder>> getOrders() async {
    await _delay();
    return List.unmodifiable(_orders);
  }

  Future<SalesOrder> addOrder(SalesOrder order) async {
    await _delay();
    _orders.insert(0, order);
    return order;
  }

  Future<SalesOrder> updateOrder(SalesOrder order) async {
    await _delay();
    final index = _orders.indexWhere((e) => e.id == order.id);
    if (index == -1) throw StateError('Order not found');
    _orders[index] = order;
    return order;
  }

  Future<List<Delivery>> getDeliveries() async {
    await _delay();
    return List.unmodifiable(_deliveries);
  }

  Future<Delivery> addDelivery(Delivery delivery) async {
    await _delay();
    _deliveries.insert(0, delivery);
    return delivery;
  }

  Future<Delivery> updateDelivery(Delivery delivery) async {
    await _delay();
    final index = _deliveries.indexWhere((e) => e.id == delivery.id);
    if (index == -1) throw StateError('Delivery not found');
    _deliveries[index] = delivery;
    return delivery;
  }

  Future<List<SalesReturn>> getReturns() async {
    await _delay();
    return List.unmodifiable(_returns);
  }

  Future<SalesReturn> addReturn(SalesReturn salesReturn) async {
    await _delay();
    _returns.insert(0, salesReturn);
    return salesReturn;
  }

  Future<SalesReturn> updateReturn(SalesReturn salesReturn) async {
    await _delay();
    final index = _returns.indexWhere((e) => e.id == salesReturn.id);
    if (index == -1) throw StateError('Return not found');
    _returns[index] = salesReturn;
    return salesReturn;
  }

  Future<SalesDashboard> getDashboard() async {
    await _delay();
    return SalesDashboard.demo;
  }
}
