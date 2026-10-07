import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/delivery.dart';
import 'package:giroz_erp/features/sales/data/models/quotation.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_catalog_item.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_create_request.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_form_lookups.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/sales_dashboard.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order.dart';
import 'package:giroz_erp/features/sales/data/models/sales_return.dart';

class SalesRepository {
  SalesRepository(this._client) {
    _seed();
  }

  final ApiClient _client;

  final List<Quotation> _quotations = [];
  final List<SalesOrder> _orders = [];
  final List<Delivery> _deliveries = [];
  final List<SalesReturn> _returns = [];

  void _seed() {
    final now = DateTime.now();
    _quotations.addAll([
      Quotation(
        id: 'q1',
        number: 'QTN-8821',
        customerName: 'Global Logistics Inc.',
        amount: 12500,
        status: 'Draft',
        createdAt: DateTime(2023, 10, 28),
        expiryDate: DateTime(2023, 11, 12),
        currency: 'EGP',
        associatedBy: 'Sarah Jenkins',
        leadName: 'Trade Expo 2023',
        paymentTerm: 'Net 30 Days',
        notes:
            'Client requested expedited shipping for the hardware components. 5% loyalty discount applied to the service fee module. Terms pending final legal review for the South Africa region branch.',
        lineItems: const [
          SalesOrderLineItem(
            name: 'Industrial Compressor',
            sku: 'XP-500',
            description: 'Model: XP-500',
            quantity: 1,
            unit: 'Unit',
            unitPrice: 8500,
          ),
          SalesOrderLineItem(
            name: 'Hydraulic Hose 2m',
            description: 'High Pressure',
            quantity: 2,
            unit: 'Units',
            unitPrice: 2000,
          ),
        ],
      ),
      Quotation(
        id: 'q2',
        number: 'QTN-8819',
        customerName: 'Starlight Retail Group',
        amount: 45210,
        status: 'Sent',
        createdAt: DateTime(2023, 10, 26),
        expiryDate: DateTime(2023, 11, 10),
        currency: 'EGP',
        associatedBy: 'Ahmed Hassan',
      ),
      Quotation(
        id: 'q3',
        number: 'QTN-8795',
        customerName: 'Apex Manufacturing',
        amount: 8900,
        status: 'Expired',
        createdAt: DateTime(2023, 10, 15),
        expiryDate: DateTime(2023, 10, 30),
        currency: 'EGP',
        associatedBy: 'Sarah Jenkins',
      ),
      Quotation(
        id: 'q4',
        number: 'QTN-8782',
        customerName: 'Horizon Tech Solutions',
        amount: 112000,
        status: 'Sent',
        createdAt: DateTime(2023, 10, 12),
        expiryDate: DateTime(2023, 10, 25),
        currency: 'EGP',
        associatedBy: 'Omar Farouk',
      ),
    ]);

    _orders.addAll([
      SalesOrder(
        id: 'o1',
        number: 'SO-4592',
        customerName: 'Global Logistics Inc.',
        amount: 14500,
        status: 'Confirmed',
        orderDate: DateTime(2023, 10, 24),
        quotationNumber: 'QTN-8821',
        currency: 'EGP',
        salesRep: 'Sarah Jenkins',
        paymentTerms: 'Net 30',
        primaryContact: 'Michael Chen',
        billingAddress: '42 Business Bay, Unit 102\nCairo, Egypt',
        shippingAddress: 'Warehouse 7, Zone B\nAlexandria, Egypt',
        taxPercent: 14,
        shippingFee: 250,
        lineItems: const [
          SalesOrderLineItem(
            name: 'Industrial Compressor',
            quantity: 1,
            unitPrice: 8500,
            unit: 'Unit',
          ),
          SalesOrderLineItem(
            name: 'Hydraulic Hose 2m',
            quantity: 2,
            unitPrice: 1250,
            unit: 'Units',
          ),
          SalesOrderLineItem(
            name: 'Standard Fitting Kit',
            quantity: 3,
            unitPrice: 500,
            unit: 'Units',
          ),
        ],
      ),
      SalesOrder(
        id: 'o2',
        number: 'SO-4593',
        customerName: 'Horizon Tech Solutions',
        amount: 8499.57,
        status: 'Confirmed',
        orderDate: DateTime(2023, 10, 27),
        quotationNumber: 'QTN-8822',
        currency: 'EGP',
        salesRep: 'Sarah Johnson',
        paymentTerms: 'Net 30',
        primaryContact: 'Alex Rivera',
        billingAddress: '18 Nile Corniche\nGiza, Egypt',
        shippingAddress: '18 Nile Corniche\nGiza, Egypt',
        taxPercent: 14,
        shippingFee: 120,
        lineItems: const [
          SalesOrderLineItem(
            name: 'Network Switch 24-Port',
            quantity: 2,
            unitPrice: 3200,
            unit: 'Units',
          ),
          SalesOrderLineItem(
            name: 'Cat6 Cable Box',
            quantity: 1,
            unitPrice: 950.50,
            unit: 'Unit',
          ),
        ],
      ),
      SalesOrder(
        id: 'o3',
        number: 'SO-4594',
        customerName: 'Apex Retail Ventures',
        amount: 22288,
        status: 'Processing',
        orderDate: DateTime(2023, 10, 26),
        quotationNumber: 'QTN-8823',
        currency: 'EGP',
        salesRep: 'Michael Chen',
        paymentTerms: 'Net 60',
        primaryContact: 'Nora Adel',
        billingAddress: '55 Mall Road\nNew Cairo, Egypt',
        shippingAddress: 'DC Hub 3\n10th of Ramadan, Egypt',
        taxPercent: 14,
        shippingFee: 400,
        lineItems: const [
          SalesOrderLineItem(
            name: 'POS Terminal Pro',
            quantity: 4,
            unitPrice: 4500,
            unit: 'Units',
          ),
          SalesOrderLineItem(
            name: 'Receipt Paper Pack',
            quantity: 10,
            unitPrice: 120,
            unit: 'Units',
          ),
        ],
      ),
      SalesOrder(
        id: 'o4',
        number: 'SO-4595',
        customerName: 'Blue Coast Marine',
        amount: 5710.20,
        status: 'Confirmed',
        orderDate: DateTime(2023, 10, 25),
        quotationNumber: 'QTN-8824',
        currency: 'EGP',
        salesRep: 'John Smith',
        paymentTerms: 'COD (Cash on Delivery)',
        primaryContact: 'Omar Farid',
        billingAddress: 'Marina Gate 2\nAlexandria, Egypt',
        shippingAddress: 'Dock 14\nAlexandria Port, Egypt',
        taxPercent: 14,
        shippingFee: 90,
        lineItems: const [
          SalesOrderLineItem(
            name: 'Marine Anchor Rope',
            quantity: 2,
            unitPrice: 1800,
            unit: 'Units',
          ),
          SalesOrderLineItem(
            name: 'Deck Cleat Set',
            quantity: 1,
            unitPrice: 1330,
            unit: 'Unit',
          ),
        ],
      ),
      SalesOrder(
        id: 'o5',
        number: 'SO-4596',
        customerName: 'Pinnacle Consulting',
        amount: 19922,
        status: 'Pending',
        orderDate: DateTime(2023, 10, 25),
        quotationNumber: 'QTN-8825',
        currency: 'EGP',
        salesRep: 'Sarah Johnson',
        paymentTerms: 'Advance Payment',
        primaryContact: 'Lina Hassan',
        billingAddress: 'Smart Village Bldg B\nGiza, Egypt',
        shippingAddress: 'Smart Village Bldg B\nGiza, Egypt',
        taxPercent: 14,
        shippingFee: 200,
        lineItems: const [
          SalesOrderLineItem(
            name: 'Strategy Workshop Pack',
            quantity: 1,
            unitPrice: 12000,
            unit: 'Unit',
          ),
          SalesOrderLineItem(
            name: 'Consulting Hours',
            quantity: 10,
            unitPrice: 530,
            unit: 'Hours',
          ),
        ],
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
        createdAt: now.subtract(const Duration(days: 14)),
        trackingNumber: 'TRK-884201',
        driverName: 'Karim Nabil',
        phone: '+20 100 555 2211',
        carrier: 'Aramex',
        shippingAddress: '12 Nile Corniche, Cairo, Egypt',
        packagesCount: 3,
        notes: 'Left with reception. Signature collected.',
        lineItems: const [
          DeliveryLineItem(name: 'Industrial Sensor Kit', quantity: 2, sku: 'SN-100'),
          DeliveryLineItem(name: 'Mounting Brackets', quantity: 8, sku: 'MB-22'),
        ],
      ),
      Delivery(
        id: 'd2',
        number: 'DL-3002',
        orderNumber: 'SO-2002',
        customerName: 'Desert Logistics',
        status: 'In Progress',
        deliveryDate: now.add(const Duration(days: 1)),
        createdAt: now.subtract(const Duration(days: 2)),
        trackingNumber: 'TRK-884318',
        driverName: 'Omar Farouk',
        phone: '+20 111 222 3344',
        carrier: 'FedEx',
        shippingAddress: 'Warehouse 4, 6th October City',
        packagesCount: 2,
        notes: 'Call before arrival. Dock closes at 5 PM.',
        lineItems: const [
          DeliveryLineItem(name: 'ERP License Pack', quantity: 1, sku: 'LIC-ERP'),
          DeliveryLineItem(name: 'Training Manuals', quantity: 5, unit: 'box'),
        ],
      ),
      Delivery(
        id: 'd3',
        number: 'DL-3003',
        orderNumber: 'SO-2001',
        customerName: 'Horizon Retail',
        status: 'Pending',
        deliveryDate: now.add(const Duration(days: 3)),
        createdAt: now,
        trackingNumber: 'TRK-884450',
        driverName: 'Layla Mansour',
        phone: '+20 122 987 6543',
        carrier: 'Local Courier',
        shippingAddress: '45 Tahrir St, Giza',
        packagesCount: 1,
        lineItems: const [
          DeliveryLineItem(name: 'POS Terminal', quantity: 4, sku: 'POS-9'),
        ],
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
        createdAt: now.subtract(const Duration(days: 1)),
        reason: 'Damaged packaging',
        refundMethod: 'Store Credit',
        warehouse: 'Cairo Main WH',
        phone: '+20 100 555 2211',
        pickupAddress: '12 Nile Corniche, Cairo, Egypt',
        notes: 'Photos of damage attached by customer.',
        lineItems: const [
          ReturnLineItem(
            name: 'Mounting Brackets',
            quantity: 2,
            unitPrice: 225,
            sku: 'MB-22',
          ),
        ],
      ),
      SalesReturn(
        id: 'r2',
        number: 'RT-4002',
        orderNumber: 'SO-1990',
        customerName: 'Gulf Tech LLC',
        amount: 1200,
        status: 'Approved',
        returnDate: now.subtract(const Duration(days: 6)),
        createdAt: now.subtract(const Duration(days: 8)),
        reason: 'Wrong item shipped',
        refundMethod: 'Bank Transfer',
        warehouse: 'Alexandria WH',
        approvedBy: 'Sarah Jenkins',
        phone: '+20 155 444 7788',
        pickupAddress: 'Building B, Smart Village',
        notes: 'Replacement already scheduled.',
        lineItems: const [
          ReturnLineItem(
            name: 'Network Switch 24-Port',
            quantity: 1,
            unitPrice: 1200,
            sku: 'NS-24',
          ),
        ],
      ),
    ]);
  }

  Future<void> _delay() => Future<void>.delayed(AppConstants.mockLatency);

  Future<List<Quotation>> getQuotations() async {
    await _delay();
    return List.unmodifiable(_quotations);
  }

  Future<QuotationFormLookups> getQuotationFormLookups({
    required String customerId,
  }) async {
    final raw = await _readLookups(
      ApiConfig.quotationsFormData,
      emptyMessage: 'Empty quotation form-data response',
      queryParameters: {'customerId': customerId},
    );
    if (raw is! Map) {
      throw const ApiException(message: 'Empty quotation form-data response');
    }
    return QuotationFormLookups.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<QuotationItemsPage> getQuotationItems({
    required String customerId,
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final raw = await _readLookups(
      ApiConfig.quotationsItems,
      emptyMessage: 'Empty quotation items response',
      queryParameters: {
        'customerId': customerId,
        'pageNumber': pageNumber,
        'pageSize': pageSize,
      },
    );
    if (raw is! Map) {
      throw const ApiException(message: 'Empty quotation items response');
    }
    return QuotationItemsPage.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<Quotation> createQuotation(QuotationCreateRequest request) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.quotationsCreate,
      data: request.toJson(),
    );
    final body = res.data;
    if (body == null) {
      throw const ApiException(message: 'Empty quotation create response');
    }
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(envelope, 'Failed to create quotation'),
      );
    }
    final payload = ApiEnvelope.payload(envelope);
    final created = _quotationFromCreate(payload, request);
    _quotations.insert(0, created);
    return created;
  }

  Future<Quotation> addQuotation(Quotation quotation) async {
    await _delay();
    _quotations.insert(0, quotation);
    return quotation;
  }

  Future<Object?> _readLookups(
    String path, {
    required String emptyMessage,
    Map<String, dynamic>? queryParameters,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      path,
      queryParameters: queryParameters,
    );
    final body = res.data;
    if (body == null) throw ApiException(message: emptyMessage);
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(envelope, emptyMessage),
      );
    }
    return ApiEnvelope.payload(envelope);
  }

  Quotation _quotationFromCreate(
    Object? payload,
    QuotationCreateRequest request,
  ) {
    final map = payload is Map
        ? Map<String, dynamic>.from(payload)
        : <String, dynamic>{};
    final number = jsonText(jsonAt(map, 'Number'));
    final id = jsonText(jsonAt(map, 'Id'));
    final amount = jsonNumber(jsonAt(map, 'AfterTaxAmount'));
    return Quotation(
      id: id.isEmpty ? 'q_${DateTime.now().millisecondsSinceEpoch}' : id,
      number: number.isEmpty
          ? 'QTN-${DateTime.now().millisecondsSinceEpoch % 10000}'
          : number,
      customerName: request.vendorOrCustomerName,
      amount: amount > 0 ? amount : request.afterDiscountAmount,
      status: 'Draft',
      createdAt: request.dateStart,
      expiryDate: request.dateExpired,
      currency: request.currencyId,
      notes: request.description.isEmpty ? null : request.description,
      associatedBy: request.salesId,
      leadName: request.leadId,
      paymentTerm: request.paymentTermId,
      lineItems: request.lineItems,
    );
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
