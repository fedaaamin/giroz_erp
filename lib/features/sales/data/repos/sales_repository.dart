import 'dart:io';

import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/customer_country_page.dart';
import 'package:giroz_erp/features/sales/data/models/create_customer_draft.dart';
import 'package:giroz_erp/features/sales/data/models/created_customer.dart';
import 'package:giroz_erp/features/sales/data/models/deliverable_order_item.dart';
import 'package:giroz_erp/features/sales/data/models/delivery.dart';
import 'package:giroz_erp/features/sales/data/models/delivery_create_request.dart';
import 'package:giroz_erp/features/sales/data/models/quotation.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_catalog_item.dart';

import 'package:giroz_erp/features/sales/data/models/quotation_convert_result.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_create_request.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_form_lookups.dart';
import 'package:giroz_erp/features/sales/data/models/order_filter_lookups.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lookup_page.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_update_request.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/sales_dashboard.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/sales_dashboard_filters.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order.dart';
import 'package:giroz_erp/features/sales/data/models/sales_paged_list.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order_update_request.dart';
import 'package:giroz_erp/features/sales/data/models/eligible_delivery.dart';
import 'package:giroz_erp/features/sales/data/models/return_create_request.dart';
import 'package:giroz_erp/features/sales/data/models/sales_return.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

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
          SalesOrderLineItem(
            name: 'Industrial Sensor Kit',
            quantity: 2,
            unitPrice: 0,
            sku: 'SN-100',
          ),
          SalesOrderLineItem(
            name: 'Mounting Brackets',
            quantity: 8,
            unitPrice: 0,
            sku: 'MB-22',
          ),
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
          SalesOrderLineItem(
            name: 'ERP License Pack',
            quantity: 1,
            unitPrice: 0,
            sku: 'LIC-ERP',
          ),
          SalesOrderLineItem(
            name: 'Training Manuals',
            quantity: 5,
            unitPrice: 0,
            unit: 'box',
          ),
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
          SalesOrderLineItem(
            name: 'POS Terminal',
            quantity: 4,
            unitPrice: 0,
            sku: 'POS-9',
          ),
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
            quantity: 2.0,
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
            quantity: 1.0,
            unitPrice: 1200,
            sku: 'NS-24',
          ),
        ],
      ),
    ]);
  }

  Future<void> _delay() => Future<void>.delayed(AppConstants.mockLatency);

  Future<SalesPagedList<Quotation>> getQuotations({
    int pageNumber = 1,
    int pageSize = SalesPagedList.pageSize,
  }) async {
    final raw = await _readLookups(
      ApiConfig.quotations,
      emptyMessage: 'Empty quotations response',
      queryParameters: _pageQuery(pageNumber, pageSize),
    );
    return _pagedList(
      raw,
      pageNumber: pageNumber,
      pageSize: pageSize,
      mapRow: Quotation.fromJson,
    );
  }

  Future<Quotation> getQuotationById(String id) async {
    final raw = await _readLookups(
      ApiConfig.quotationById(id),
      emptyMessage: 'Empty quotation details response',
    );
    if (raw is! Map) {
      throw const ApiException(message: 'Empty quotation details response');
    }
    return Quotation.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<String> downloadOrderPdf({
    required String id,
    required String fileName,
  }) async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(root.path, 'sales_orders'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final path = p.join(dir.path, _safePdfFileName(fileName));
    await _client.dio.download(ApiConfig.orderPdf(id), path);
    return path;
  }

  Future<String> downloadDeliveryPdf({
    required String id,
    required String fileName,
  }) async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(root.path, 'deliveries'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final path = p.join(dir.path, _safePdfFileName(fileName));
    await _client.dio.download(ApiConfig.deliveryPdf(id), path);
    return path;
  }

  Future<String> downloadQuotationPdf({
    required String id,
    required String fileName,
  }) async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(root.path, 'quotations'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final safeName = _safePdfFileName(fileName);
    final path = p.join(dir.path, safeName);
    await _client.dio.download(ApiConfig.quotationPdf(id), path);
    return path;
  }

  String _safePdfFileName(String number) {
    final raw = number.replaceAll('#', '').trim();
    final safe = raw.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final base = safe.isEmpty ? 'quotation' : safe;
    return base.toLowerCase().endsWith('.pdf') ? base : '$base.pdf';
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

  Future<QuotationLookupPage> getQuotationCustomers({
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final raw = await _readLookups(
      ApiConfig.quotationsCustomers,
      emptyMessage: 'Empty quotation customers response',
      queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
    );
    if (raw is! Map) {
      throw const ApiException(message: 'Empty quotation customers response');
    }
    return QuotationLookupPage.fromJson(
      Map<String, dynamic>.from(raw),
      mapRow: QuotationLookupOption.fromCustomerJson,
    );
  }

  Future<QuotationLookupPage> getQuotationSalesPersons({
    String customerId = '',
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final raw = await _readLookups(
      ApiConfig.quotationsFormData,
      emptyMessage: 'Empty quotation form-data response',
      queryParameters: {
        'customerId': customerId,
        'pageNumber': pageNumber,
        'pageSize': pageSize,
      },
    );
    if (raw is! Map) {
      throw const ApiException(message: 'Empty quotation form-data response');
    }
    final map = Map<String, dynamic>.from(raw);
    final salesRaw = jsonAt(map, 'SalesPersons');
    if (salesRaw is Map) {
      return QuotationLookupPage.fromJson(Map<String, dynamic>.from(salesRaw));
    }
    return QuotationLookupPage.fromFlatList(
      [
        for (final row in jsonMaps(salesRaw))
          QuotationLookupOption.fromJson(row),
      ],
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
  }

  Future<QuotationFormLookups> getOrderFormLookups({
    required String customerId,
  }) async {
    final raw = await _readLookups(
      ApiConfig.ordersFormData,
      emptyMessage: 'Empty sales order form-data response',
      queryParameters: {'customerId': customerId},
    );
    if (raw is! Map) {
      throw const ApiException(message: 'Empty sales order form-data response');
    }
    return QuotationFormLookups.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<QuotationLookupPage> getOrderCustomers({
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final raw = await _readLookups(
      ApiConfig.ordersCustomers,
      emptyMessage: 'Empty sales order customers response',
      queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
    );
    if (raw is! Map) {
      throw const ApiException(message: 'Empty sales order customers response');
    }
    return QuotationLookupPage.fromJson(
      Map<String, dynamic>.from(raw),
      mapRow: QuotationLookupOption.fromCustomerJson,
    );
  }

  Future<QuotationLookupPage> getOrderSalesPersons({
    String customerId = '',
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final raw = await _readLookups(
      ApiConfig.ordersFormData,
      emptyMessage: 'Empty sales order form-data response',
      queryParameters: {
        'customerId': customerId,
        'pageNumber': pageNumber,
        'pageSize': pageSize,
      },
    );
    if (raw is! Map) {
      throw const ApiException(message: 'Empty sales order form-data response');
    }
    final map = Map<String, dynamic>.from(raw);
    final salesRaw = jsonAt(map, 'SalesPersons');
    if (salesRaw is Map) {
      return QuotationLookupPage.fromJson(Map<String, dynamic>.from(salesRaw));
    }
    return QuotationLookupPage.fromFlatList(
      [
        for (final row in jsonMaps(salesRaw))
          QuotationLookupOption.fromJson(row),
      ],
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
  }

  Future<QuotationItemsPage> getOrderItems({
    required String customerId,
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final raw = await _readLookups(
      ApiConfig.ordersItems,
      emptyMessage: 'Empty sales order items response',
      queryParameters: {
        'customerId': customerId,
        'pageNumber': pageNumber,
        'pageSize': pageSize,
      },
    );
    if (raw is! Map) {
      throw const ApiException(message: 'Empty sales order items response');
    }
    return QuotationItemsPage.fromJson(Map<String, dynamic>.from(raw));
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
      ApiConfig.quotations,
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
    if (payload is Map) {
      final mapped = Quotation.fromJson(Map<String, dynamic>.from(payload));
      if (mapped.id.isNotEmpty && mapped.number.isNotEmpty) return mapped;
    }
    return _quotationFromCreate(payload, request);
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

  Future<Quotation> updateQuotation(QuotationUpdateRequest request) async {
    final res = await _client.put<Map<String, dynamic>>(
      ApiConfig.quotationById(request.quotation.id),
      data: request.toJson(),
    );
    final body = res.data;
    if (body == null) {
      throw const ApiException(message: 'Empty quotation update response');
    }
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(envelope, 'Failed to update quotation'),
      );
    }
    final payload = ApiEnvelope.payload(envelope);
    if (payload is Map) {
      final mapped = Quotation.fromJson(Map<String, dynamic>.from(payload));
      if (mapped.id.isNotEmpty) return mapped;
    }
    return getQuotationById(request.quotation.id);
  }

  Future<void> deleteQuotation(String id) async {
    final res = await _client.delete<Map<String, dynamic>>(
      ApiConfig.quotationById(id),
    );
    final body = res.data;
    if (body == null) return;
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(envelope, 'Failed to delete quotation'),
      );
    }
  }

  Future<Quotation?> confirmQuotation(String id) {
    return _postQuotationAction(
      ApiConfig.quotationConfirm(id),
      emptyMessage: 'Empty quotation confirm response',
      failureMessage: 'Failed to confirm quotation',
    );
  }

  Future<QuotationConvertResult> convertQuotationToOrder(
    Quotation quotation,
  ) async {
    var detail = quotation;
    if (detail.lineItems.isEmpty) {
      detail = await getQuotationById(quotation.id);
    }
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.quotationConvertToOrder(detail.id),
    );
    final body = res.data;
    if (body == null) {
      throw const ApiException(message: 'Empty quotation convert response');
    }
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(
          envelope,
          'Failed to convert quotation to order',
        ),
      );
    }
    final payload = ApiEnvelope.payload(envelope);
    if (payload is! Map) {
      throw const ApiException(message: 'Empty quotation convert response');
    }
    final result = QuotationConvertResult.fromJson(
      Map<String, dynamic>.from(payload),
    );
    if (result.salesOrderId.isEmpty) {
      throw const ApiException(
        message: 'Convert response missing SalesOrderId',
      );
    }
    return result;
  }

  Future<List<DeliverableOrderItem>> getDeliverableItems(String orderId) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.orderDeliverableItems(orderId),
    );
    final body = res.data;
    if (body == null) {
      throw const ApiException(message: 'Empty deliverable items response');
    }
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(
          envelope,
          'Failed to load deliverable items',
        ),
      );
    }
    return [
      for (final row in jsonMaps(ApiEnvelope.payload(envelope)))
        DeliverableOrderItem.fromJson(row),
    ];
  }

  Future<DeliveryCreateResult> createDelivery(
    DeliveryCreateRequest request,
  ) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.salesDeliveries,
      data: request.toJson(),
    );
    final body = res.data;
    if (body == null) {
      throw const ApiException(message: 'Empty delivery create response');
    }
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    final message = _createDeliveryNotice(envelope);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: message.isEmpty ? 'Failed to create delivery' : message,
      );
    }
    final delivery = _createdDelivery(envelope);
    if (delivery == null) {
      throw ApiException(
        message: message.isEmpty ? 'Empty delivery create response' : message,
      );
    }
    return DeliveryCreateResult(delivery: delivery, message: message);
  }

  Future<SalesOrder> getOrderById(String id) async {
    final raw = await _readLookups(
      ApiConfig.orderById(id),
      emptyMessage: 'Empty sales order details response',
    );
    if (raw is! Map) {
      throw const ApiException(message: 'Empty sales order details response');
    }
    return SalesOrder.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<Quotation?> _postQuotationAction(
    String path, {
    required String emptyMessage,
    required String failureMessage,
  }) async {
    final res = await _client.post<Map<String, dynamic>>(path);
    final body = res.data;
    if (body == null) throw ApiException(message: emptyMessage);
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(envelope, failureMessage),
      );
    }
    final payload = ApiEnvelope.payload(envelope);
    if (payload is! Map) return null;
    final mapped = Quotation.fromJson(Map<String, dynamic>.from(payload));
    if (mapped.id.isEmpty) return null;
    return mapped;
  }

  Future<OrderFilterLookups> getOrderFilterLookups() {
    return _filterLookups(
      ApiConfig.ordersFiltersLookup,
      'Empty sales order filter lookup response',
    );
  }

  Future<OrderFilterLookups> getQuotationFilterLookups() {
    return _filterLookups(
      ApiConfig.quotationsFiltersLookup,
      'Empty quotation filter lookup response',
    );
  }

  Future<DashboardFilterLookups> getDashboardFilterLookups() async {
    const empty = 'Empty dashboard filter lookup response';
    final raw = await _readLookups(
      ApiConfig.dashboardFiltersLookup,
      emptyMessage: empty,
    );
    if (raw is! Map) throw const ApiException(message: empty);
    return DashboardFilterLookups.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<QuotationLookupPage> getDashboardCustomers({
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final raw = await _readLookups(
      ApiConfig.dashboardCustomers,
      emptyMessage: 'Empty dashboard customers response',
      queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
    );
    final items = [
      for (final row in jsonMaps(raw))
        QuotationLookupOption.fromDashboardCustomerJson(row),
    ];
    return QuotationLookupPage(
      items: items,
      pageNumber: pageNumber,
      pageSize: pageSize,
      totalCount: items.length,
      totalPages: 1,
      hasPreviousPage: pageNumber > 1,
      hasNextPage: items.isNotEmpty,
    );
  }

  Future<OrderFilterLookups> _filterLookups(String path, String empty) async {
    final raw = await _readLookups(path, emptyMessage: empty);
    if (raw is! Map) throw ApiException(message: empty);
    return OrderFilterLookups.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<SalesPagedList<SalesOrder>> getOrders({
    int pageNumber = 1,
    int pageSize = SalesPagedList.pageSize,
  }) async {
    final raw = await _readLookups(
      ApiConfig.salesOrders,
      emptyMessage: 'Empty sales orders response',
      queryParameters: _pageQuery(pageNumber, pageSize),
    );
    return _pagedList(
      raw,
      pageNumber: pageNumber,
      pageSize: pageSize,
      mapRow: SalesOrder.fromJson,
    );
  }

  Future<SalesOrder?> confirmOrder(String id) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.orderConfirm(id),
    );
    final body = res.data;
    if (body == null) {
      throw const ApiException(message: 'Empty sales order confirm response');
    }
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(
          envelope,
          'Failed to confirm sales order',
        ),
      );
    }
    final payload = ApiEnvelope.payload(envelope);
    if (payload is! Map) return null;
    final mapped = SalesOrder.fromJson(Map<String, dynamic>.from(payload));
    if (mapped.id.isEmpty) return null;
    return mapped;
  }

  Future<SalesOrder?> cancelOrder(String id) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.orderCancel(id),
    );
    final body = res.data;
    if (body == null) {
      throw const ApiException(message: 'Empty sales order cancel response');
    }
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(
          envelope,
          'Failed to cancel sales order',
        ),
      );
    }
    final payload = ApiEnvelope.payload(envelope);
    if (payload is! Map) return null;
    final mapped = SalesOrder.fromJson(Map<String, dynamic>.from(payload));
    if (mapped.id.isEmpty) return null;
    return mapped;
  }

  Future<SalesOrder> createOrder(SalesOrder order) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.salesOrders,
      data: SalesOrderUpdateRequest(order).toJson(),
    );
    final body = res.data;
    if (body == null) {
      throw const ApiException(message: 'Empty sales order create response');
    }
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(
          envelope,
          'Failed to create sales order',
        ),
      );
    }
    final payload = ApiEnvelope.payload(envelope);
    if (payload is Map) {
      final mapped = SalesOrder.fromJson(Map<String, dynamic>.from(payload));
      if (mapped.id.isNotEmpty) return mapped;
    }
    return order;
  }

  Future<SalesOrder> addOrder(SalesOrder order) async {
    await _delay();
    _orders.insert(0, order);
    return order;
  }

  Future<void> deleteOrder(String id) async {
    final res = await _client.delete<Map<String, dynamic>>(
      ApiConfig.orderById(id),
    );
    final body = res.data;
    if (body == null) return;
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(
          envelope,
          'Failed to delete sales order',
        ),
      );
    }
  }

  Future<SalesOrder> updateOrder(SalesOrder order) async {
    final res = await _client.put<Map<String, dynamic>>(
      ApiConfig.orderById(order.id),
      data: SalesOrderUpdateRequest(order).toJson(),
    );
    final body = res.data;
    if (body == null) {
      throw const ApiException(message: 'Empty sales order update response');
    }
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(
          envelope,
          'Failed to update sales order',
        ),
      );
    }
    final payload = ApiEnvelope.payload(envelope);
    if (payload is Map) {
      final mapped = SalesOrder.fromJson(Map<String, dynamic>.from(payload));
      if (mapped.id.isNotEmpty) return mapped;
    }
    return getOrderById(order.id);
  }

  Future<List<Delivery>> getDeliveries() async {
    final raw = await _readLookups(
      ApiConfig.salesDeliveries,
      emptyMessage: 'Empty deliveries response',
    );
    return [for (final row in jsonMaps(raw)) Delivery.fromJson(row)];
  }

  Future<Delivery> getDeliveryById(String id) async {
    final raw = await _readLookups(
      ApiConfig.deliveryById(id),
      emptyMessage: 'Empty delivery details response',
    );
    if (raw is! Map) {
      throw const ApiException(message: 'Empty delivery details response');
    }
    final delivery = Delivery.fromJson(Map<String, dynamic>.from(raw));
    if (delivery.id.isEmpty) {
      throw const ApiException(message: 'Empty delivery details response');
    }
    return delivery;
  }

  Future<DeliveryCreateResult> markDeliveryDelivered(String id) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.deliveryConfirm(id),
    );
    final body = res.data;
    if (body == null) {
      throw const ApiException(message: 'Failed to confirm delivery');
    }
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    final message = _createDeliveryNotice(envelope);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: message.isEmpty ? 'Failed to confirm delivery' : message,
      );
    }
    final delivery = _createdDelivery(envelope);
    if (delivery == null) {
      throw ApiException(
        message: message.isEmpty ? 'Failed to confirm delivery' : message,
      );
    }
    return DeliveryCreateResult(delivery: delivery, message: message);
  }

  Future<String> cancelDelivery(String id) {
    return _deliveryActionMessage(
      ApiConfig.deliveryCancel(id),
      'Failed to cancel delivery',
    );
  }

  Future<String> deleteDelivery(String id) async {
    final res = await _client.delete<Map<String, dynamic>>(
      ApiConfig.deliveryById(id),
    );
    return _deliveryActionBody(res.data, 'Failed to delete delivery');
  }

  Future<String> _deliveryActionMessage(String path, String failure) async {
    final res = await _client.post<Map<String, dynamic>>(path);
    return _deliveryActionBody(res.data, failure);
  }

  Future<Delivery> addDelivery(Delivery delivery) async {
    await _delay();
    _deliveries.insert(0, delivery);
    return delivery;
  }

  Future<Delivery> updateDeliveryShipDate({
    required String id,
    required DateTime shipDate,
  }) async {
    final res = await _client.put<Map<String, dynamic>>(
      ApiConfig.deliveryDate(id),
      data: {'DeliveryDate': deliveryUtcShipDate(shipDate)},
    );
    return _deliveryAfterWrite(res.data, id, 'Failed to update delivery date');
  }

  Future<Delivery> _deliveryAfterWrite(
    Map<String, dynamic>? body,
    String id,
    String failure,
  ) async {
    if (body == null) throw ApiException(message: failure);
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(message: ApiEnvelope.messageOf(envelope, failure));
    }
    final payload = ApiEnvelope.payload(envelope);
    if (payload is Map) {
      final mapped = Delivery.fromJson(Map<String, dynamic>.from(payload));
      if (mapped.id.isNotEmpty) return mapped;
    }
    return getDeliveryById(id);
  }

  Future<Delivery> updateDelivery(Delivery delivery) async {
    await _delay();
    final index = _deliveries.indexWhere((e) => e.id == delivery.id);
    if (index == -1) throw StateError('Delivery not found');
    _deliveries[index] = delivery;
    return delivery;
  }

  Future<SalesPagedList<SalesReturn>> getReturns({
    int pageNumber = 1,
    int pageSize = SalesPagedList.pageSize,
  }) async {
    final raw = await _readLookups(
      ApiConfig.salesReturns,
      emptyMessage: 'Empty returns response',
      queryParameters: _pageQuery(pageNumber, pageSize),
    );
    return _pagedList(
      raw,
      pageNumber: pageNumber,
      pageSize: pageSize,
      mapRow: SalesReturn.fromJson,
    );
  }

  Future<QuotationLookupPage> getReturnCustomers({
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final raw = await _readLookups(
      ApiConfig.returnCustomers,
      emptyMessage: 'Empty return customers response',
      queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
    );
    return _lookupPage(
      raw,
      pageNumber: pageNumber,
      pageSize: pageSize,
      mapRow: QuotationLookupOption.fromJson,
    );
  }

  Future<EligibleDeliveryPage> getEligibleDeliveries({
    String? customer,
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final raw = await _readLookups(
      ApiConfig.returnEligibleDeliveries,
      emptyMessage: 'Empty eligible deliveries response',
      queryParameters: _eligibleDeliveryQuery(
        customer: customer,
        pageNumber: pageNumber,
        pageSize: pageSize,
      ),
    );
    final page = _lookupPage(
      raw,
      pageNumber: pageNumber,
      pageSize: pageSize,
      mapRow: (row) => QuotationLookupOption(
        id: jsonText(jsonAt(row, 'DeliveryId')),
        name: jsonText(jsonAt(row, 'DeliveryNumber')),
      ),
    );
    return EligibleDeliveryPage(
      items: [
        for (final row in _lookupRows(raw)) EligibleDelivery.fromJson(row),
      ],
      pageNumber: page.pageNumber,
      hasNextPage: page.hasNextPage,
    );
  }

  Future<List<ReturnableDeliveryItem>> getReturnableItems(
    String deliveryId,
  ) async {
    final raw = await _readLookups(
      ApiConfig.returnableItems(deliveryId),
      emptyMessage: 'Empty returnable items response',
    );
    return [
      for (final row in jsonMaps(raw)) ReturnableDeliveryItem.fromJson(row),
    ];
  }

  Future<SalesReturn> createReturn(CreateSalesReturnRequest request) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.salesReturns,
      data: request.toJson(),
    );
    return _returnAfterWrite(
      res.data,
      '',
      'Empty sales return create response',
      allowRefetch: false,
    );
  }

  Future<SalesReturn> receiveReturn(String id) {
    return _postedReturn(
      ApiConfig.returnReceive(id),
      emptyMessage: 'Empty sales return receive response',
      failureMessage: 'Failed to receive sales return',
    );
  }

  Future<SalesReturn> updateReturnItem({
    required String returnId,
    required String itemId,
    required double quantity,
    String? issueNote,
  }) async {
    final res = await _client.put<Map<String, dynamic>>(
      ApiConfig.returnItem(returnId, itemId),
      data: {'Quantity': quantity, 'IssueNote': issueNote ?? ''},
    );
    return _returnAfterWrite(
      res.data,
      returnId,
      'Failed to update return item',
    );
  }

  Future<SalesReturn> deleteReturnItem({
    required String returnId,
    required String itemId,
  }) async {
    final res = await _client.delete<Map<String, dynamic>>(
      ApiConfig.returnItem(returnId, itemId),
    );
    return _returnAfterWrite(
      res.data,
      returnId,
      'Failed to remove return item',
    );
  }

  Future<SalesReturn> confirmReturn(String id) {
    return _postedReturn(
      ApiConfig.returnConfirm(id),
      emptyMessage: 'Empty sales return confirm response',
      failureMessage: 'Failed to confirm sales return',
    );
  }

  Future<SalesReturn> cancelReturn(String id) {
    return _postedReturn(
      ApiConfig.returnCancel(id),
      emptyMessage: 'Empty sales return cancel response',
      failureMessage: 'Failed to cancel sales return',
    );
  }

  Future<SalesReturn> _postedReturn(
    String path, {
    required String emptyMessage,
    required String failureMessage,
  }) async {
    final res = await _client.post<Map<String, dynamic>>(path);
    final body = res.data;
    if (body == null) throw ApiException(message: emptyMessage);
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(envelope, failureMessage),
      );
    }
    final mapped = _returnFromPayload(envelope);
    if (mapped == null) throw ApiException(message: emptyMessage);
    return mapped;
  }

  Future<SalesReturn> _returnAfterWrite(
    Map<String, dynamic>? body,
    String id,
    String failure, {
    bool allowRefetch = true,
  }) async {
    if (body == null) return _returnOrRefetch(null, id, failure, allowRefetch);
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(message: ApiEnvelope.messageOf(envelope, failure));
    }
    return _returnOrRefetch(
      _returnFromPayload(envelope),
      id,
      failure,
      allowRefetch,
    );
  }

  Future<SalesReturn> _returnOrRefetch(
    SalesReturn? mapped,
    String id,
    String failure,
    bool allowRefetch,
  ) {
    if (mapped != null) return Future.value(mapped);
    if (allowRefetch && id.isNotEmpty) return getReturnById(id);
    throw ApiException(message: failure);
  }

  SalesReturn? _returnFromPayload(Map<String, dynamic> envelope) {
    final payload = ApiEnvelope.payload(envelope);
    if (payload is! Map) return null;
    final mapped = SalesReturn.fromJson(Map<String, dynamic>.from(payload));
    if (mapped.id.isEmpty) return null;
    return mapped;
  }

  Future<void> deleteReturn(String id) async {
    final res = await _client.delete<Map<String, dynamic>>(
      ApiConfig.returnById(id),
    );
    final body = res.data;
    if (body == null) return;
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(
          envelope,
          'Failed to delete sales return',
        ),
      );
    }
  }

  Future<String> downloadReturnPdf({
    required String id,
    required String fileName,
  }) async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(root.path, 'returns'));
    if (!await dir.exists()) await dir.create(recursive: true);
    final path = p.join(dir.path, _safePdfFileName(fileName));
    await _client.dio.download(ApiConfig.returnPdf(id), path);
    return path;
  }

  Future<SalesReturn> getReturnById(String id) async {
    final raw = await _readLookups(
      ApiConfig.returnById(id),
      emptyMessage: 'Empty return details response',
    );
    if (raw is! Map) {
      throw const ApiException(message: 'Empty return details response');
    }
    final salesReturn = SalesReturn.fromJson(Map<String, dynamic>.from(raw));
    if (salesReturn.id.isEmpty) {
      throw const ApiException(message: 'Empty return details response');
    }
    return salesReturn;
  }

  Future<SalesReturn> updateReturn(SalesReturn salesReturn) async {
    await _delay();
    final index = _returns.indexWhere((e) => e.id == salesReturn.id);
    if (index == -1) throw StateError('Return not found');
    _returns[index] = salesReturn;
    return salesReturn;
  }

  Future<SalesDashboard> getDashboard({
    SalesDashboardFilters filters = SalesDashboardFilters.empty,
  }) async {
    const empty = 'Empty sales dashboard response';
    final raw = await _readLookups(
      ApiConfig.salesDashboard,
      emptyMessage: empty,
      queryParameters: _dashboardQuery(filters),
    );
    if (raw is! Map) throw const ApiException(message: empty);
    return SalesDashboard.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<QuotationLookupPage> getPaymentTerms({
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final raw = await _readLookups(
      ApiConfig.paymentTerms,
      emptyMessage: 'Empty payment terms response',
      queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
    );
    return _lookupPage(
      raw,
      pageNumber: pageNumber,
      pageSize: pageSize,
      mapRow: QuotationLookupOption.fromJson,
    );
  }

  Future<CustomerCountryPage> getCountries({
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final raw = await _readLookups(
      ApiConfig.countries,
      emptyMessage: 'Empty countries response',
      queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
    );
    return CustomerCountryPage.fromPayload(
      raw,
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
  }

  Future<CreatedCustomer> createCustomer(CreateCustomerDraft draft) async {
    final name = draft.name.trim();
    if (name.isEmpty) {
      throw const ApiException(message: 'Customer name is required');
    }
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.customers,
      data: draft.toJson(),
    );
    final body = res.data;
    if (body == null) {
      throw const ApiException(message: 'Empty customer create response');
    }
    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(envelope, 'Failed to create customer'),
      );
    }
    return _createdCustomer(ApiEnvelope.payload(envelope), name);
  }
}

CreatedCustomer _createdCustomer(Object? payload, String typedName) {
  final json = payload is Map
      ? Map<String, dynamic>.from(payload)
      : <String, dynamic>{};
  final id = jsonText(jsonAt(json, 'Id'));
  if (id.isEmpty) {
    throw const ApiException(message: 'Empty customer create response');
  }
  final responseName = jsonText(jsonAt(json, 'Name'));
  return CreatedCustomer(
    id: id,
    name: responseName.isEmpty ? typedName : responseName,
  );
}

SalesPagedList<T> _pagedList<T>(
  Object? raw, {
  required int pageNumber,
  required int pageSize,
  required T Function(Map<String, dynamic> row) mapRow,
}) {
  final json = raw is Map
      ? Map<String, dynamic>.from(raw)
      : <String, dynamic>{};
  final items = [for (final row in _lookupRows(raw)) mapRow(row)];
  return SalesPagedList(
    items: items,
    pageNumber: pageNumber,
    hasNextPage: _hasNextLookup(json, items.length, pageSize, pageNumber),
  );
}

Map<String, dynamic> _pageQuery(int pageNumber, int pageSize) {
  return {'pageNumber': pageNumber, 'pageSize': pageSize};
}

QuotationLookupPage _lookupPage(
  Object? raw, {
  required int pageNumber,
  required int pageSize,
  required QuotationLookupOption Function(Map<String, dynamic> row) mapRow,
}) {
  final rows = _lookupRows(raw);
  final json = raw is Map
      ? Map<String, dynamic>.from(raw)
      : <String, dynamic>{};
  final items = [for (final row in rows) mapRow(row)];
  return QuotationLookupPage(
    items: items,
    pageNumber: pageNumber,
    pageSize: pageSize,
    totalCount: items.length,
    totalPages: _hasNextLookup(json, items.length, pageSize, pageNumber)
        ? pageNumber + 1
        : pageNumber,
    hasPreviousPage: pageNumber > 1,
    hasNextPage: _hasNextLookup(json, items.length, pageSize, pageNumber),
  );
}

List<Map<String, dynamic>> _lookupRows(Object? raw) {
  if (raw is Map) {
    final json = Map<String, dynamic>.from(raw);
    final items = jsonAt(json, 'Items');
    if (items != null) return jsonMaps(items);
  }
  return jsonMaps(raw);
}

bool _hasNextLookup(
  Map<String, dynamic> json,
  int itemCount,
  int pageSize,
  int pageNumber,
) {
  final flag = jsonAt(json, 'HasNextPage');
  if (flag != null) return jsonFlag(flag);
  final totalPages = jsonNumber(jsonAt(json, 'TotalPages')).toInt();
  if (totalPages > 0) return pageNumber < totalPages;
  return itemCount >= pageSize;
}

Map<String, dynamic> _eligibleDeliveryQuery({
  required String? customer,
  required int pageNumber,
  required int pageSize,
}) {
  final query = <String, dynamic>{
    'pageNumber': pageNumber,
    'pageSize': pageSize,
  };
  final name = customer?.trim() ?? '';
  if (name.isNotEmpty) query['customer'] = name;
  return query;
}

Map<String, dynamic>? _dashboardQuery(SalesDashboardFilters filters) {
  final query = <String, dynamic>{};
  final from = _dashboardDate(filters.fromDate);
  final to = _dashboardDate(filters.toDate);
  final preset = filters.datePresetKey?.trim() ?? '';
  final customerId = filters.customerId?.trim() ?? '';
  final userId = filters.userId?.trim() ?? '';
  if (from != null) query['from'] = from;
  if (to != null) query['to'] = to;
  if (preset.isNotEmpty) query['preset'] = preset;
  if (customerId.isNotEmpty) query['customerId'] = customerId;
  if (userId.isNotEmpty) query['userIds'] = [userId];
  if (query.isEmpty) return null;
  return query;
}

String? _dashboardDate(DateTime? date) {
  if (date == null) return null;
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String _createDeliveryNotice(Map<String, dynamic> json) {
  final lines = <String>[
    ApiEnvelope.messageOf(json),
    ..._deliveryErrorLines(json['Errors'] ?? json['errors']),
    ..._deliveryErrorLines(json['FieldErrors'] ?? json['fieldErrors']),
    ..._deliveryErrorLines(json['Warnings'] ?? json['warnings']),
  ];
  return lines.where((line) => line.trim().isNotEmpty).join('\n');
}

Delivery? _createdDelivery(Map<String, dynamic> envelope) {
  final payload = ApiEnvelope.payload(envelope);
  if (payload is! Map) return null;
  final delivery = Delivery.fromJson(Map<String, dynamic>.from(payload));
  if (delivery.id.isEmpty) return null;
  return delivery;
}

List<String> _deliveryErrorLines(Object? raw) {
  if (raw is List) {
    return [
      for (final item in raw) _deliveryErrorLine(item),
    ].where((line) => line.isNotEmpty).toList();
  }
  if (raw is Map) return _deliveryMapLines(raw);
  final line = _deliveryErrorLine(raw);
  return line.isEmpty ? const [] : [line];
}

List<String> _deliveryMapLines(Map raw) {
  final lines = <String>[];
  for (final entry in raw.entries) {
    final value = entry.value;
    if (value is List) {
      lines.addAll(_deliveryErrorLines(value));
      continue;
    }
    final line = _deliveryErrorLine(value);
    if (line.isNotEmpty) lines.add(line);
  }
  return lines;
}

String _deliveryErrorLine(Object? raw) {
  if (raw is Map) {
    return jsonText(
      raw['Message'] ??
          raw['message'] ??
          raw['ErrorMessage'] ??
          raw['errorMessage'],
    );
  }
  return jsonText(raw);
}

String _deliveryActionBody(Map<String, dynamic>? body, String failure) {
  if (body == null) return '';
  final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
  final message = _createDeliveryNotice(envelope);
  if (!ApiEnvelope.isSuccess(envelope)) {
    throw ApiException(message: message.isEmpty ? failure : message);
  }
  return message;
}
