import 'package:giroz_erp/core/networking/json_fields.dart';

/// Field-force role inside the tracker module (not the Giroz auth role).
enum TrackerFieldRole { salesman, supervisor }

enum SyncStatus { synced, failed }

enum VisitStatus { planned, checkedIn, completed }

enum ApprovalType { creditOverride, discount, returnApproval, newCustomer }

enum ApprovalStatus { pending, approved, rejected }

enum InvoiceType { cash, credit, creditNote, debitNote }

enum PaymentMethod { cash, cheque, bankTransfer, onAccount }

enum ReturnDisposition { saleable, quarantine }

enum RepStatus { idle, traveling, visiting }

enum MatchStatus { pending, matched, unmatched }

class TrackerUserAccount {
  const TrackerUserAccount({
    required this.id,
    required this.username,
    required this.displayName,
    required this.displayNameEn,
    required this.companyCode,
    required this.role,
    required this.deviceId,
    required this.discountCeilingPct,
    required this.phone,
    this.teamName = '',
    this.permissions = const {
      'invoice',
      'discount',
      'cancelInvoice',
      'registerCustomer',
      'reprint',
      'settle',
    },
  });

  final String id;
  final String username;
  final String displayName;
  final String displayNameEn;
  final String companyCode;
  final TrackerFieldRole role;
  final String deviceId;
  final double discountCeilingPct;
  final String phone;
  final String teamName;
  final Set<String> permissions;

  bool can(String perm) => permissions.contains(perm);

  String name(bool isAr) => isAr ? displayName : displayNameEn;

  TrackerUserAccount copyWith({String? deviceId, Set<String>? permissions}) =>
      TrackerUserAccount(
        id: id,
        username: username,
        displayName: displayName,
        displayNameEn: displayNameEn,
        companyCode: companyCode,
        role: role,
        deviceId: deviceId ?? this.deviceId,
        discountCeilingPct: discountCeilingPct,
        phone: phone,
        teamName: teamName,
        permissions: permissions ?? this.permissions,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'displayName': displayName,
    'displayNameEn': displayNameEn,
    'companyCode': companyCode,
    'role': role.name,
    'deviceId': deviceId,
    'discountCeilingPct': discountCeilingPct,
    'phone': phone,
    'teamName': teamName,
  };

  factory TrackerUserAccount.fromJson(Map<String, dynamic> json) {
    final displayName = jsonText(json['displayName']);
    final displayNameEn = jsonText(json['displayNameEn']);
    return TrackerUserAccount(
      id: jsonText(json['id']),
      username: jsonText(json['username']),
      displayName: displayName,
      displayNameEn: displayNameEn.isEmpty ? displayName : displayNameEn,
      companyCode: jsonText(json['companyCode']),
      role: _enumByName(
        TrackerFieldRole.values,
        json['role'],
        TrackerFieldRole.salesman,
      ),
      deviceId: jsonText(json['deviceId']),
      discountCeilingPct: jsonNumber(json['discountCeilingPct']),
      phone: jsonText(json['phone']),
      teamName: jsonText(json['teamName']),
    );
  }
}

/// Reads an enum by its `name`; unknown or missing values use [fallback].
T _enumByName<T extends Enum>(List<T> values, Object? raw, T fallback) {
  final name = jsonText(raw);
  return values.where((value) => value.name == name).firstOrNull ?? fallback;
}

List<T> _listOf<T>(Object? raw, T Function(Map<String, dynamic>) parseItem) {
  return [for (final item in jsonMaps(raw)) parseItem(item)];
}

List<String> _textList(Object? raw) {
  if (raw is! List) return const [];
  return [for (final item in raw) item.toString()];
}

T? _optional<T>(Object? raw, T Function(Map<String, dynamic>) parseItem) {
  final map = jsonMap(raw);
  if (map == null) return null;
  return parseItem(map);
}

String? _nullableText(Object? raw) {
  final text = jsonText(raw);
  return text.isEmpty ? null : text;
}

double? _nullableNumber(Object? raw) => raw == null ? null : jsonNumber(raw);

int? _nullableInt(Object? raw) => raw == null ? null : jsonInt(raw);

DateTime _dateOrEpoch(Object? raw) {
  return jsonDate(raw) ?? DateTime.fromMillisecondsSinceEpoch(0);
}

class Uom {
  const Uom({
    required this.code,
    required this.name,
    required this.factorToBase,
  });

  factory Uom.fromJson(Map<String, dynamic> json) => Uom(
    code: jsonText(json['code']),
    name: jsonText(json['name']),
    factorToBase: jsonNumber(json['factorToBase']),
  );

  final String code;
  final String name;
  final double factorToBase;
}

class Product {
  const Product({
    required this.id,
    required this.sku,
    required this.name,
    required this.nameEn,
    required this.category,
    required this.barcode,
    required this.uoms,
    required this.vatRate,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: jsonText(json['id']),
    sku: jsonText(json['sku']),
    name: jsonText(json['name']),
    nameEn: jsonText(json['nameEn']),
    category: jsonText(json['category']),
    barcode: jsonText(json['barcode']),
    uoms: _listOf(json['uoms'], Uom.fromJson),
    vatRate: jsonNumber(json['vatRate']),
  );

  final String id;
  final String sku;
  final String name;
  final String nameEn;
  final String category;
  final String barcode;
  final List<Uom> uoms;
  final double vatRate;

  String label(bool isAr) => isAr ? name : nameEn;
  Uom get baseUom => uoms.first;
}

class PriceList {
  const PriceList({required this.id, required this.name, required this.prices});

  factory PriceList.fromJson(Map<String, dynamic> json) {
    final rawPrices = jsonMap(json['prices']) ?? const <String, dynamic>{};
    return PriceList(
      id: jsonText(json['id']),
      name: jsonText(json['name']),
      prices: {
        for (final entry in rawPrices.entries)
          entry.key: jsonNumber(entry.value),
      },
    );
  }

  final String id;
  final String name;
  final Map<String, double> prices;

  double priceOf(String productId) => prices[productId] ?? 0;
}

class Promotion {
  const Promotion({
    required this.id,
    required this.title,
    required this.titleEn,
    required this.detail,
  });

  factory Promotion.fromJson(Map<String, dynamic> json) => Promotion(
    id: jsonText(json['id']),
    title: jsonText(json['title']),
    titleEn: jsonText(json['titleEn']),
    detail: jsonText(json['detail']),
  );

  final String id;
  final String title;
  final String titleEn;
  final String detail;
}

class AgingBucket {
  const AgingBucket({required this.label, required this.amount});

  factory AgingBucket.fromJson(Map<String, dynamic> json) => AgingBucket(
    label: jsonText(json['label']),
    amount: jsonNumber(json['amount']),
  );

  final String label;
  final double amount;
}

class VisitHistoryItem {
  const VisitHistoryItem({
    required this.at,
    required this.outcome,
    this.amount = 0,
  });

  factory VisitHistoryItem.fromJson(Map<String, dynamic> json) =>
      VisitHistoryItem(
        at: _dateOrEpoch(json['at']),
        outcome: jsonText(json['outcome']),
        amount: jsonNumber(json['amount']),
      );

  final DateTime at;
  final String outcome;
  final double amount;
}

class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.nameEn,
    required this.address,
    required this.phone,
    required this.lat,
    required this.lng,
    required this.geofenceRadiusM,
    required this.balance,
    required this.creditLimit,
    required this.aging,
    required this.lastVisit,
    required this.lastOrderAmount,
    required this.priceListId,
    required this.promoIds,
    required this.sequence,
    required this.distanceKm,
    required this.trn,
    this.areaId = '',
    this.areaName = '',
    this.areaNameEn = '',
    this.lastInvoiceNos = const [],
    this.visitHistory = const [],
    this.suggestedTasks = const [],
  });

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
    id: jsonText(json['id']),
    name: jsonText(json['name']),
    nameEn: jsonText(json['nameEn']),
    address: jsonText(json['address']),
    phone: jsonText(json['phone']),
    lat: jsonNumber(json['lat']),
    lng: jsonNumber(json['lng']),
    geofenceRadiusM: jsonNumber(json['geofenceRadiusM']),
    balance: jsonNumber(json['balance']),
    creditLimit: jsonNumber(json['creditLimit']),
    aging: _listOf(json['aging'], AgingBucket.fromJson),
    lastVisit: jsonDate(json['lastVisit']),
    lastOrderAmount: jsonNumber(json['lastOrderAmount']),
    priceListId: jsonText(json['priceListId']),
    promoIds: _textList(json['promoIds']),
    sequence: jsonInt(json['sequence']),
    distanceKm: jsonNumber(json['distanceKm']),
    trn: jsonText(json['trn']),
    areaId: jsonText(json['areaId']),
    areaName: jsonText(json['areaName']),
    areaNameEn: jsonText(json['areaNameEn']),
    lastInvoiceNos: _textList(json['lastInvoiceNos']),
    visitHistory: _listOf(json['visitHistory'], VisitHistoryItem.fromJson),
    suggestedTasks: _listOf(json['suggestedTasks'], TaskChecklistItem.fromJson),
  );

  final String id;
  final String name;
  final String nameEn;
  final String address;
  final String phone;
  final double lat;
  final double lng;
  final double geofenceRadiusM;
  final double balance;
  final double creditLimit;
  final List<AgingBucket> aging;
  final DateTime? lastVisit;
  final double lastOrderAmount;
  final String priceListId;
  final List<String> promoIds;
  final int sequence;
  final double distanceKm;
  final String trn;
  final String areaId;
  final String areaName;
  final String areaNameEn;
  final List<String> lastInvoiceNos;
  final List<VisitHistoryItem> visitHistory;

  /// Tasks suggested when registering this outlet (used on visit check-in).
  final List<TaskChecklistItem> suggestedTasks;

  String label(bool isAr) => isAr ? name : nameEn;
  String areaLabel(bool isAr) =>
      isAr ? areaName : (areaNameEn.isEmpty ? areaName : areaNameEn);
  double get availableCredit => creditLimit - balance;

  Customer copyWith({
    double? balance,
    DateTime? lastVisit,
    double? lastOrderAmount,
    List<String>? lastInvoiceNos,
    List<VisitHistoryItem>? visitHistory,
    String? areaId,
    String? areaName,
    String? areaNameEn,
    List<TaskChecklistItem>? suggestedTasks,
  }) => Customer(
    id: id,
    name: name,
    nameEn: nameEn,
    address: address,
    phone: phone,
    lat: lat,
    lng: lng,
    geofenceRadiusM: geofenceRadiusM,
    balance: balance ?? this.balance,
    creditLimit: creditLimit,
    aging: aging,
    lastVisit: lastVisit ?? this.lastVisit,
    lastOrderAmount: lastOrderAmount ?? this.lastOrderAmount,
    priceListId: priceListId,
    promoIds: promoIds,
    sequence: sequence,
    distanceKm: distanceKm,
    trn: trn,
    areaId: areaId ?? this.areaId,
    areaName: areaName ?? this.areaName,
    areaNameEn: areaNameEn ?? this.areaNameEn,
    lastInvoiceNos: lastInvoiceNos ?? this.lastInvoiceNos,
    visitHistory: visitHistory ?? this.visitHistory,
    suggestedTasks: suggestedTasks ?? this.suggestedTasks,
  );
}

class JourneyStop {
  const JourneyStop({
    required this.sequence,
    required this.customerId,
    required this.status,
    this.checklist = const [],
  });

  factory JourneyStop.fromJson(Map<String, dynamic> json) => JourneyStop(
    sequence: jsonInt(json['sequence']),
    customerId: jsonText(json['customerId']),
    status: _enumByName(
      VisitStatus.values,
      json['status'],
      VisitStatus.planned,
    ),
    checklist: _listOf(json['checklist'], TaskChecklistItem.fromJson),
  );

  final int sequence;
  final String customerId;
  final VisitStatus status;

  /// Supervisor-defined visit tasks for this stop (build itinerary).
  final List<TaskChecklistItem> checklist;

  JourneyStop copyWith({
    VisitStatus? status,
    List<TaskChecklistItem>? checklist,
  }) => JourneyStop(
    sequence: sequence,
    customerId: customerId,
    status: status ?? this.status,
    checklist: checklist ?? this.checklist,
  );
}

class LoadLine {
  const LoadLine({
    required this.productId,
    required this.qtyExpected,
    required this.qtyConfirmed,
  });

  factory LoadLine.fromJson(Map<String, dynamic> json) => LoadLine(
    productId: jsonText(json['productId']),
    qtyExpected: jsonNumber(json['qtyExpected']),
    qtyConfirmed: jsonNumber(json['qtyConfirmed']),
  );

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'qtyExpected': qtyExpected,
    'qtyConfirmed': qtyConfirmed,
  };

  final String productId;
  final double qtyExpected;
  final double qtyConfirmed;

  LoadLine copyWith({double? qtyConfirmed}) => LoadLine(
    productId: productId,
    qtyExpected: qtyExpected,
    qtyConfirmed: qtyConfirmed ?? this.qtyConfirmed,
  );
}

class LoadRequest {
  const LoadRequest({
    required this.id,
    required this.confirmed,
    required this.lines,
    this.erpTransferNo,
  });

  factory LoadRequest.fromJson(Map<String, dynamic> json) => LoadRequest(
    id: jsonText(json['id']),
    confirmed: jsonFlag(json['confirmed']),
    lines: _listOf(json['lines'], LoadLine.fromJson),
    erpTransferNo: _nullableText(json['erpTransferNo']),
  );

  final String id;
  final bool confirmed;
  final List<LoadLine> lines;
  final String? erpTransferNo;

  LoadRequest copyWith({
    bool? confirmed,
    List<LoadLine>? lines,
    String? erpTransferNo,
  }) => LoadRequest(
    id: id,
    confirmed: confirmed ?? this.confirmed,
    lines: lines ?? this.lines,
    erpTransferNo: erpTransferNo ?? this.erpTransferNo,
  );
}

class VanStockLine {
  const VanStockLine({
    required this.productId,
    required this.qtySaleable,
    required this.qtyQuarantine,
  });

  factory VanStockLine.fromJson(Map<String, dynamic> json) => VanStockLine(
    productId: jsonText(json['productId']),
    qtySaleable: jsonNumber(json['qtySaleable']),
    qtyQuarantine: jsonNumber(json['qtyQuarantine']),
  );

  final String productId;
  final double qtySaleable;
  final double qtyQuarantine;

  VanStockLine copyWith({double? qtySaleable, double? qtyQuarantine}) =>
      VanStockLine(
        productId: productId,
        qtySaleable: qtySaleable ?? this.qtySaleable,
        qtyQuarantine: qtyQuarantine ?? this.qtyQuarantine,
      );
}

enum VisitTaskKind { check, shelf, photo, file }

class VisitTask {
  const VisitTask({
    required this.id,
    required this.title,
    required this.done,
    this.titleEn,
    this.kind = VisitTaskKind.check,
    this.attachmentName,
  });

  factory VisitTask.fromJson(Map<String, dynamic> json) => VisitTask(
    id: jsonText(json['id']),
    title: jsonText(json['title']),
    titleEn: _nullableText(json['titleEn']),
    done: jsonFlag(json['done']),
    kind: _enumByName(VisitTaskKind.values, json['kind'], VisitTaskKind.check),
    attachmentName: _nullableText(json['attachmentName']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'titleEn': titleEn,
    'done': done,
    'kind': kind.name,
    'attachmentName': attachmentName,
  };

  final String id;
  final String title;
  final String? titleEn;
  final bool done;
  final VisitTaskKind kind;
  final String? attachmentName;

  String titleOf(bool isAr) => isAr ? title : (titleEn ?? title);

  VisitTask copyWith({bool? done, String? attachmentName, String? titleEn}) =>
      VisitTask(
        id: id,
        title: title,
        titleEn: titleEn ?? this.titleEn,
        done: done ?? this.done,
        kind: kind,
        attachmentName: attachmentName ?? this.attachmentName,
      );
}

enum TaskPriority { high, medium, low }

/// One checklist line on a supervisor-assigned task (from Giroz create-task).
class TaskChecklistItem {
  const TaskChecklistItem({
    required this.id,
    required this.title,
    this.detail = '',
    this.kind = VisitTaskKind.check,
  });

  factory TaskChecklistItem.fromJson(Map<String, dynamic> json) =>
      TaskChecklistItem(
        id: jsonText(json['id']),
        title: jsonText(json['title']),
        detail: jsonText(json['detail']),
        kind: _enumByName(
          VisitTaskKind.values,
          json['kind'],
          VisitTaskKind.check,
        ),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'detail': detail,
    'kind': kind.name,
  };

  final String id;
  final String title;
  final String detail;
  final VisitTaskKind kind;

  /// Encode list for approval payload (`Map` of string keys).
  static String encodeList(List<TaskChecklistItem> items) => items
      .map(
        (c) =>
            '${c.id}\t${c.kind.name}\t${c.title.replaceAll('\t', ' ')}\t${c.detail.replaceAll('\t', ' ')}',
      )
      .join('\n');

  static List<TaskChecklistItem> decodeList(String raw) {
    if (raw.trim().isEmpty) return const [];
    final out = <TaskChecklistItem>[];
    for (final line in raw.split('\n')) {
      if (line.trim().isEmpty) continue;
      final p = line.split('\t');
      final kindName = p.length > 1 ? p[1] : '';
      final kind =
          VisitTaskKind.values.where((k) => k.name == kindName).firstOrNull ??
          VisitTaskKind.check;
      out.add(
        TaskChecklistItem(
          id: p.isNotEmpty ? p[0] : 't',
          kind: kind,
          title: p.length > 2 ? p[2] : line,
          detail: p.length > 3 ? p[3] : '',
        ),
      );
    }
    return out;
  }
}

/// Task assigned by a supervisor to a salesman (day-level, not tied to one visit).
class AssignedTask {
  const AssignedTask({
    required this.id,
    required this.userId,
    required this.title,
    required this.createdAt,
    this.kind = VisitTaskKind.check,
    this.done = false,
    this.createdByName = '',
    this.areaId,
    this.areaName,
    this.customerId,
    this.customerName,
    this.lat,
    this.lng,
    this.checklist = const [],
    this.priority = TaskPriority.medium,
    this.dueAt,
    this.fromItinerary = false,
  });

  factory AssignedTask.fromJson(Map<String, dynamic> json) => AssignedTask(
    id: jsonText(json['id']),
    userId: jsonText(json['userId']),
    title: jsonText(json['title']),
    createdAt: _dateOrEpoch(json['createdAt']),
    kind: _enumByName(VisitTaskKind.values, json['kind'], VisitTaskKind.check),
    done: jsonFlag(json['done']),
    createdByName: jsonText(json['createdByName']),
    areaId: _nullableText(json['areaId']),
    areaName: _nullableText(json['areaName']),
    customerId: _nullableText(json['customerId']),
    customerName: _nullableText(json['customerName']),
    lat: _nullableNumber(json['lat']),
    lng: _nullableNumber(json['lng']),
    checklist: _listOf(json['checklist'], TaskChecklistItem.fromJson),
    priority: _enumByName(
      TaskPriority.values,
      json['priority'],
      TaskPriority.medium,
    ),
    dueAt: jsonDate(json['dueAt']),
    fromItinerary: jsonFlag(json['fromItinerary']),
  );

  final String id;
  final String userId;
  final String title;
  final VisitTaskKind kind;
  final bool done;
  final DateTime createdAt;
  final String createdByName;
  final String? areaId;
  final String? areaName;
  final String? customerId;
  final String? customerName;
  final double? lat;
  final double? lng;
  final List<TaskChecklistItem> checklist;
  final TaskPriority priority;
  final DateTime? dueAt;
  final bool fromItinerary;

  AssignedTask copyWith({bool? done}) => AssignedTask(
    id: id,
    userId: userId,
    title: title,
    kind: kind,
    done: done ?? this.done,
    createdAt: createdAt,
    createdByName: createdByName,
    areaId: areaId,
    areaName: areaName,
    customerId: customerId,
    customerName: customerName,
    lat: lat,
    lng: lng,
    checklist: checklist,
    priority: priority,
    dueAt: dueAt,
    fromItinerary: fromItinerary,
  );
}

class Visit {
  const Visit({
    required this.uuid,
    required this.customerId,
    required this.shiftId,
    this.checkInAt,
    this.checkOutAt,
    this.lat,
    this.lng,
    this.accuracyM,
    this.distanceM,
    this.batteryPct,
    this.networkState,
    this.mockLocation = false,
    this.outsideReason,
    this.tasks = const [],
  });

  factory Visit.fromJson(Map<String, dynamic> json) => Visit(
    uuid: jsonText(json['uuid']),
    customerId: jsonText(json['customerId']),
    shiftId: jsonText(json['shiftId']),
    checkInAt: jsonDate(json['checkInAt']),
    checkOutAt: jsonDate(json['checkOutAt']),
    lat: _nullableNumber(json['lat']),
    lng: _nullableNumber(json['lng']),
    accuracyM: _nullableNumber(json['accuracyM']),
    distanceM: _nullableNumber(json['distanceM']),
    batteryPct: _nullableInt(json['batteryPct']),
    networkState: _nullableText(json['networkState']),
    mockLocation: jsonFlag(json['mockLocation']),
    outsideReason: _nullableText(json['outsideReason']),
    tasks: _listOf(json['tasks'], VisitTask.fromJson),
  );

  final String uuid;
  final String customerId;
  final String shiftId;
  final DateTime? checkInAt;
  final DateTime? checkOutAt;
  final double? lat;
  final double? lng;
  final double? accuracyM;
  final double? distanceM;
  final int? batteryPct;
  final String? networkState;
  final bool mockLocation;
  final String? outsideReason;
  final List<VisitTask> tasks;

  bool get isOpen => checkInAt != null && checkOutAt == null;
  bool get isClosed => checkOutAt != null;
  bool get tasksComplete => tasks.every((t) => t.done);

  Visit copyWith({
    DateTime? checkInAt,
    DateTime? checkOutAt,
    double? lat,
    double? lng,
    double? accuracyM,
    double? distanceM,
    int? batteryPct,
    String? networkState,
    bool? mockLocation,
    String? outsideReason,
    List<VisitTask>? tasks,
  }) => Visit(
    uuid: uuid,
    customerId: customerId,
    shiftId: shiftId,
    checkInAt: checkInAt ?? this.checkInAt,
    checkOutAt: checkOutAt ?? this.checkOutAt,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    accuracyM: accuracyM ?? this.accuracyM,
    distanceM: distanceM ?? this.distanceM,
    batteryPct: batteryPct ?? this.batteryPct,
    networkState: networkState ?? this.networkState,
    mockLocation: mockLocation ?? this.mockLocation,
    outsideReason: outsideReason ?? this.outsideReason,
    tasks: tasks ?? this.tasks,
  );
}

class CartLine {
  const CartLine({
    required this.productId,
    required this.uomCode,
    required this.qty,
    required this.unitPrice,
    required this.discountPct,
    required this.vatRate,
    required this.factorToBase,
    this.promoApplied = false,
  });

  factory CartLine.fromJson(Map<String, dynamic> json) => CartLine(
    productId: jsonText(json['productId']),
    uomCode: jsonText(json['uomCode']),
    qty: jsonNumber(json['qty']),
    unitPrice: jsonNumber(json['unitPrice']),
    discountPct: jsonNumber(json['discountPct']),
    vatRate: jsonNumber(json['vatRate']),
    factorToBase: jsonNumber(json['factorToBase']),
    promoApplied: jsonFlag(json['promoApplied']),
  );

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'uomCode': uomCode,
    'qty': qty,
    'unitPrice': unitPrice,
    'discountPct': discountPct,
    'vatRate': vatRate,
    'factorToBase': factorToBase,
    'promoApplied': promoApplied,
  };

  final String productId;
  final String uomCode;
  final double qty;
  final double unitPrice;
  final double discountPct;
  final double vatRate;
  final double factorToBase;
  final bool promoApplied;

  double get qtyBase => qty * factorToBase;
  double get lineGross => unitPrice * qty;
  double get lineDiscount => lineGross * discountPct / 100;
  double get lineNet => lineGross - lineDiscount;
  double get lineVat => lineNet * vatRate;
  double get lineTotal => lineNet + lineVat;

  CartLine copyWith({
    double? qty,
    double? discountPct,
    String? uomCode,
    double? unitPrice,
    double? factorToBase,
    bool? promoApplied,
  }) => CartLine(
    productId: productId,
    uomCode: uomCode ?? this.uomCode,
    qty: qty ?? this.qty,
    unitPrice: unitPrice ?? this.unitPrice,
    discountPct: discountPct ?? this.discountPct,
    vatRate: vatRate,
    factorToBase: factorToBase ?? this.factorToBase,
    promoApplied: promoApplied ?? this.promoApplied,
  );
}

class Cart {
  const Cart({
    this.customerId,
    this.lines = const [],
    this.note = '',
    this.invoiceType = InvoiceType.credit,
    this.promoLabel,
  });

  factory Cart.fromJson(Map<String, dynamic> json) => Cart(
    customerId: _nullableText(json['customerId']),
    lines: _listOf(json['lines'], CartLine.fromJson),
    note: jsonText(json['note']),
    invoiceType: _enumByName(
      InvoiceType.values,
      json['invoiceType'],
      InvoiceType.credit,
    ),
    promoLabel: _nullableText(json['promoLabel']),
  );

  Map<String, dynamic> toJson() => {
    'customerId': customerId,
    'lines': [for (final line in lines) line.toJson()],
    'note': note,
    'invoiceType': invoiceType.name,
    'promoLabel': promoLabel,
  };

  final String? customerId;
  final List<CartLine> lines;
  final String note;
  final InvoiceType invoiceType;
  final String? promoLabel;

  double get gross => lines.fold(0, (s, l) => s + l.lineGross);
  double get discount => lines.fold(0, (s, l) => s + l.lineDiscount);
  double get net => lines.fold(0, (s, l) => s + l.lineNet);
  double get vat => lines.fold(0, (s, l) => s + l.lineVat);
  double get total => lines.fold(0, (s, l) => s + l.lineTotal);
  double get maxDiscountPct {
    final manual = lines.where((l) => !l.promoApplied).toList();
    if (manual.isEmpty) return 0;
    return manual.map((l) => l.discountPct).reduce((a, b) => a > b ? a : b);
  }

  Cart copyWith({
    String? customerId,
    List<CartLine>? lines,
    String? note,
    InvoiceType? invoiceType,
    String? promoLabel,
    bool clearCustomer = false,
    bool clearPromo = false,
  }) => Cart(
    customerId: clearCustomer ? null : (customerId ?? this.customerId),
    lines: lines ?? this.lines,
    note: note ?? this.note,
    invoiceType: invoiceType ?? this.invoiceType,
    promoLabel: clearPromo ? null : (promoLabel ?? this.promoLabel),
  );
}

class FieldDocument {
  const FieldDocument({
    required this.uuid,
    required this.type,
    required this.syncStatus,
    required this.erpNumber,
    required this.customerId,
    required this.total,
    required this.createdAt,
    required this.idempotencyKey,
    this.visitId,
    this.lines = const [],
    this.printCount = 0,
    this.cancelled = false,
    this.note = '',
    this.vat = 0,
    this.net = 0,
    this.salesOrderNumber,
    this.salesmanId = '',
    this.invoiceType = InvoiceType.credit,
  });

  factory FieldDocument.fromJson(Map<String, dynamic> json) => FieldDocument(
    uuid: jsonText(json['uuid']),
    type: jsonText(json['type']),
    syncStatus: _enumByName(
      SyncStatus.values,
      json['syncStatus'],
      SyncStatus.synced,
    ),
    erpNumber: jsonText(json['erpNumber']),
    customerId: jsonText(json['customerId']),
    total: jsonNumber(json['total']),
    createdAt: _dateOrEpoch(json['createdAt']),
    idempotencyKey: jsonText(json['idempotencyKey']),
    visitId: _nullableText(json['visitId']),
    lines: _listOf(json['lines'], CartLine.fromJson),
    printCount: jsonInt(json['printCount']),
    cancelled: jsonFlag(json['cancelled']),
    note: jsonText(json['note']),
    vat: jsonNumber(json['vat']),
    net: jsonNumber(json['net']),
    salesOrderNumber: _nullableText(json['salesOrderNumber']),
    salesmanId: jsonText(json['salesmanId']),
    invoiceType: _enumByName(
      InvoiceType.values,
      json['invoiceType'],
      InvoiceType.credit,
    ),
  );

  final String uuid;
  final String type;
  final SyncStatus syncStatus;
  final String erpNumber;
  final String customerId;
  final String? visitId;
  final double total;
  final double net;
  final double vat;
  final DateTime createdAt;
  final String idempotencyKey;
  final List<CartLine> lines;
  final int printCount;
  final bool cancelled;
  final String note;
  final String? salesOrderNumber;
  final String salesmanId;
  final InvoiceType invoiceType;

  FieldDocument copyWith({
    int? printCount,
    bool? cancelled,
    SyncStatus? syncStatus,
    List<CartLine>? lines,
    double? total,
    double? net,
    double? vat,
    String? note,
  }) => FieldDocument(
    uuid: uuid,
    type: type,
    syncStatus: syncStatus ?? this.syncStatus,
    erpNumber: erpNumber,
    customerId: customerId,
    visitId: visitId,
    total: total ?? this.total,
    net: net ?? this.net,
    vat: vat ?? this.vat,
    createdAt: createdAt,
    idempotencyKey: idempotencyKey,
    lines: lines ?? this.lines,
    printCount: printCount ?? this.printCount,
    cancelled: cancelled ?? this.cancelled,
    note: note ?? this.note,
    salesOrderNumber: salesOrderNumber,
    salesmanId: salesmanId,
    invoiceType: invoiceType,
  );
}

class ChequeReceipt {
  const ChequeReceipt({
    required this.id,
    required this.shiftId,
    required this.customerId,
    required this.chequeNumber,
    required this.bankName,
    required this.dueDate,
    required this.amount,
    required this.photoAttached,
    this.handedToCashierAt,
    this.visitId,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'shiftId': shiftId,
    'visitId': visitId,
    'customerId': customerId,
    'chequeNumber': chequeNumber,
    'bankName': bankName,
    'dueDate': dueDate.toIso8601String(),
    'amount': amount,
    'photoAttached': photoAttached,
    'handedToCashierAt': handedToCashierAt?.toIso8601String(),
  };

  final String id;
  final String shiftId;
  final String? visitId;
  final String customerId;
  final String chequeNumber;
  final String bankName;
  final DateTime dueDate;
  final double amount;
  final bool photoAttached;
  final DateTime? handedToCashierAt;

  bool get handed => handedToCashierAt != null;

  ChequeReceipt copyWith({DateTime? handedToCashierAt, bool? photoAttached}) =>
      ChequeReceipt(
        id: id,
        shiftId: shiftId,
        visitId: visitId,
        customerId: customerId,
        chequeNumber: chequeNumber,
        bankName: bankName,
        dueDate: dueDate,
        amount: amount,
        photoAttached: photoAttached ?? this.photoAttached,
        handedToCashierAt: handedToCashierAt ?? this.handedToCashierAt,
      );
}

class BankTransferDeclaration {
  const BankTransferDeclaration({
    required this.id,
    required this.shiftId,
    required this.customerId,
    required this.referenceNumber,
    required this.declaredAmount,
    required this.matchStatus,
    this.matchedAt,
    this.matchedBy,
  });

  factory BankTransferDeclaration.fromJson(Map<String, dynamic> json) =>
      BankTransferDeclaration(
        id: jsonText(json['id']),
        shiftId: jsonText(json['shiftId']),
        customerId: jsonText(json['customerId']),
        referenceNumber: jsonText(json['referenceNumber']),
        declaredAmount: jsonNumber(json['declaredAmount']),
        matchStatus: _enumByName(
          MatchStatus.values,
          json['matchStatus'],
          MatchStatus.pending,
        ),
        matchedAt: jsonDate(json['matchedAt']),
        matchedBy: _nullableText(json['matchedBy']),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'shiftId': shiftId,
    'customerId': customerId,
    'referenceNumber': referenceNumber,
    'declaredAmount': declaredAmount,
    'matchStatus': matchStatus.name,
  };

  final String id;
  final String shiftId;
  final String customerId;
  final String referenceNumber;
  final double declaredAmount;
  final MatchStatus matchStatus;
  final DateTime? matchedAt;
  final String? matchedBy;

  BankTransferDeclaration copyWith({
    MatchStatus? matchStatus,
    DateTime? matchedAt,
    String? matchedBy,
  }) => BankTransferDeclaration(
    id: id,
    shiftId: shiftId,
    customerId: customerId,
    referenceNumber: referenceNumber,
    declaredAmount: declaredAmount,
    matchStatus: matchStatus ?? this.matchStatus,
    matchedAt: matchedAt ?? this.matchedAt,
    matchedBy: matchedBy ?? this.matchedBy,
  );
}

class CollectionEntry {
  const CollectionEntry({
    required this.id,
    required this.customerId,
    required this.method,
    required this.amount,
    required this.receiptNo,
    required this.createdAt,
    this.invoiceId,
    this.chequeId,
    this.transferId,
    this.salesmanId = '',
  });

  factory CollectionEntry.fromJson(Map<String, dynamic> json) =>
      CollectionEntry(
        id: jsonText(json['id']),
        customerId: jsonText(json['customerId']),
        method: _enumByName(
          PaymentMethod.values,
          json['method'],
          PaymentMethod.cash,
        ),
        amount: jsonNumber(json['amount']),
        receiptNo: jsonText(json['receiptNo']),
        createdAt: _dateOrEpoch(json['createdAt']),
        invoiceId: _nullableText(json['invoiceId']),
        chequeId: _nullableText(json['chequeId']),
        transferId: _nullableText(json['transferId']),
        salesmanId: jsonText(json['salesmanId']),
      );

  final String id;
  final String customerId;
  final PaymentMethod method;
  final double amount;
  final String receiptNo;
  final DateTime createdAt;
  final String? invoiceId;
  final String? chequeId;
  final String? transferId;
  final String salesmanId;
}

class ReturnLine {
  const ReturnLine({
    required this.productId,
    required this.qtyBase,
    required this.reason,
    required this.disposition,
  });

  factory ReturnLine.fromJson(Map<String, dynamic> json) => ReturnLine(
    productId: jsonText(json['productId']),
    qtyBase: jsonNumber(json['qtyBase']),
    reason: jsonText(json['reason']),
    disposition: _enumByName(
      ReturnDisposition.values,
      json['disposition'],
      ReturnDisposition.saleable,
    ),
  );

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'qtyBase': qtyBase,
    'reason': reason,
    'disposition': disposition.name,
  };

  final String productId;
  final double qtyBase;
  final String reason;
  final ReturnDisposition disposition;
}

/// Swap one invoice line product for another (same invoice, no new doc).
class ReplacementSwap {
  const ReplacementSwap({
    required this.outProductId,
    required this.inProductId,
    required this.qty,
  });

  Map<String, dynamic> toJson() => {
    'outProductId': outProductId,
    'inProductId': inProductId,
    'qty': qty,
  };

  final String outProductId;
  final String inProductId;
  final double qty;
}

class ReturnDoc {
  const ReturnDoc({
    required this.id,
    required this.customerId,
    required this.originalInvoiceId,
    required this.lines,
    required this.createdAt,
    required this.erpCreditNote,
  });

  factory ReturnDoc.fromJson(Map<String, dynamic> json) => ReturnDoc(
    id: jsonText(json['id']),
    customerId: jsonText(json['customerId']),
    originalInvoiceId: jsonText(json['originalInvoiceId']),
    lines: _listOf(json['lines'], ReturnLine.fromJson),
    createdAt: _dateOrEpoch(json['createdAt']),
    erpCreditNote: jsonText(json['erpCreditNote']),
  );

  final String id;
  final String customerId;
  final String originalInvoiceId;
  final List<ReturnLine> lines;
  final DateTime createdAt;
  final String erpCreditNote;
}

class ApprovalRequest {
  const ApprovalRequest({
    required this.id,
    required this.type,
    required this.status,
    required this.salesmanId,
    required this.salesmanName,
    required this.customerId,
    required this.customerName,
    required this.summary,
    required this.createdAt,
    this.reason,
    this.amount = 0,
    this.payload = const {},
  });

  factory ApprovalRequest.fromJson(Map<String, dynamic> json) {
    final rawPayload = jsonMap(json['payload']) ?? const <String, dynamic>{};
    return ApprovalRequest(
      id: jsonText(json['id']),
      type: _enumByName(
        ApprovalType.values,
        json['type'],
        ApprovalType.creditOverride,
      ),
      status: _enumByName(
        ApprovalStatus.values,
        json['status'],
        ApprovalStatus.pending,
      ),
      salesmanId: jsonText(json['salesmanId']),
      salesmanName: jsonText(json['salesmanName']),
      customerId: jsonText(json['customerId']),
      customerName: jsonText(json['customerName']),
      summary: jsonText(json['summary']),
      createdAt: _dateOrEpoch(json['createdAt']),
      reason: _nullableText(json['reason']),
      amount: jsonNumber(json['amount']),
      payload: {
        for (final entry in rawPayload.entries)
          entry.key: jsonText(entry.value),
      },
    );
  }

  final String id;
  final ApprovalType type;
  final ApprovalStatus status;
  final String salesmanId;
  final String salesmanName;
  final String customerId;
  final String customerName;
  final String summary;
  final DateTime createdAt;
  final String? reason;
  final double amount;
  final Map<String, String> payload;

  ApprovalRequest copyWith({ApprovalStatus? status, String? reason}) =>
      ApprovalRequest(
        id: id,
        type: type,
        status: status ?? this.status,
        salesmanId: salesmanId,
        salesmanName: salesmanName,
        customerId: customerId,
        customerName: customerName,
        summary: summary,
        createdAt: createdAt,
        reason: reason ?? this.reason,
        amount: amount,
        payload: payload,
      );
}

class LocationPing {
  const LocationPing({
    required this.userId,
    required this.lat,
    required this.lng,
    required this.at,
    required this.status,
    required this.accuracyM,
  });

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'lat': lat,
    'lng': lng,
    'at': at.toIso8601String(),
    'status': status.name,
    'accuracyM': accuracyM,
  };

  final String userId;
  final double lat;
  final double lng;
  final DateTime at;
  final RepStatus status;
  final double accuracyM;
}

class RepPosition {
  const RepPosition({
    required this.userId,
    required this.name,
    required this.nameEn,
    required this.lat,
    required this.lng,
    required this.updatedAt,
    required this.status,
    this.customerName,
  });

  factory RepPosition.fromJson(Map<String, dynamic> json) => RepPosition(
    userId: jsonText(json['userId']),
    name: jsonText(json['name']),
    nameEn: jsonText(json['nameEn']),
    lat: jsonNumber(json['lat']),
    lng: jsonNumber(json['lng']),
    updatedAt: _dateOrEpoch(json['updatedAt']),
    status: _enumByName(RepStatus.values, json['status'], RepStatus.idle),
    customerName: _nullableText(json['customerName']),
  );

  final String userId;
  final String name;
  final String nameEn;
  final double lat;
  final double lng;
  final DateTime updatedAt;
  final RepStatus status;
  final String? customerName;
}

class StockCountLine {
  const StockCountLine({
    required this.productId,
    required this.expected,
    required this.counted,
    this.reason = '',
  });

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'expected': expected,
    'counted': counted,
    'reason': reason,
  };

  final String productId;
  final double expected;
  final double counted;
  final String reason;

  double get variance => counted - expected;

  StockCountLine copyWith({double? counted, String? reason}) => StockCountLine(
    productId: productId,
    expected: expected,
    counted: counted ?? this.counted,
    reason: reason ?? this.reason,
  );
}

class Shift {
  const Shift({
    required this.id,
    required this.userId,
    required this.startedAt,
    required this.attendanceDone,
    required this.checklistDone,
    required this.loadConfirmed,
    required this.settled,
    required this.cashExpected,
    required this.cashDeclared,
    required this.cashInHand,
    this.endedAt,
    this.cashierConfirmed = false,
    this.attendanceLat,
    this.attendanceLng,
  });

  factory Shift.fromJson(Map<String, dynamic> json) => Shift(
    id: jsonText(json['id']),
    userId: jsonText(json['userId']),
    startedAt: _dateOrEpoch(json['startedAt']),
    attendanceDone: jsonFlag(json['attendanceDone']),
    checklistDone: jsonFlag(json['checklistDone']),
    loadConfirmed: jsonFlag(json['loadConfirmed']),
    settled: jsonFlag(json['settled']),
    cashExpected: jsonNumber(json['cashExpected']),
    cashDeclared: jsonNumber(json['cashDeclared']),
    cashInHand: jsonNumber(json['cashInHand']),
    endedAt: jsonDate(json['endedAt']),
    cashierConfirmed: jsonFlag(json['cashierConfirmed']),
    attendanceLat: _nullableNumber(json['attendanceLat']),
    attendanceLng: _nullableNumber(json['attendanceLng']),
  );

  final String id;
  final String userId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final bool attendanceDone;
  final bool checklistDone;
  final bool loadConfirmed;
  final bool settled;
  final bool cashierConfirmed;
  final double cashExpected;
  final double cashDeclared;
  final double cashInHand;
  final double? attendanceLat;
  final double? attendanceLng;

  bool get dayReady => attendanceDone && loadConfirmed;

  Shift copyWith({
    bool? attendanceDone,
    bool? checklistDone,
    bool? loadConfirmed,
    bool? settled,
    bool? cashierConfirmed,
    double? cashExpected,
    double? cashDeclared,
    double? cashInHand,
    DateTime? endedAt,
    double? attendanceLat,
    double? attendanceLng,
  }) => Shift(
    id: id,
    userId: userId,
    startedAt: startedAt,
    endedAt: endedAt ?? this.endedAt,
    attendanceDone: attendanceDone ?? this.attendanceDone,
    checklistDone: checklistDone ?? this.checklistDone,
    loadConfirmed: loadConfirmed ?? this.loadConfirmed,
    settled: settled ?? this.settled,
    cashierConfirmed: cashierConfirmed ?? this.cashierConfirmed,
    cashExpected: cashExpected ?? this.cashExpected,
    cashDeclared: cashDeclared ?? this.cashDeclared,
    cashInHand: cashInHand ?? this.cashInHand,
    attendanceLat: attendanceLat ?? this.attendanceLat,
    attendanceLng: attendanceLng ?? this.attendanceLng,
  );
}

class AppConfig {
  const AppConfig({
    required this.vehicleChecklistRequired,
    required this.blockMockLocation,
    required this.companyTrn,
    required this.companyName,
    required this.companyNameEn,
    required this.companyAddress,
  });

  factory AppConfig.fromJson(Map<String, dynamic> json) => AppConfig(
    vehicleChecklistRequired: jsonFlag(json['vehicleChecklistRequired']),
    blockMockLocation: jsonFlag(json['blockMockLocation']),
    companyTrn: jsonText(json['companyTrn']),
    companyName: jsonText(json['companyName']),
    companyNameEn: jsonText(json['companyNameEn']),
    companyAddress: jsonText(json['companyAddress']),
  );

  final bool vehicleChecklistRequired;
  final bool blockMockLocation;
  final String companyTrn;
  final String companyName;
  final String companyNameEn;
  final String companyAddress;
}

class MasterData {
  const MasterData({
    required this.syncedAt,
    required this.customers,
    required this.products,
    required this.priceLists,
    required this.journey,
    required this.load,
    required this.stock,
    required this.promotions,
    required this.config,
  });

  factory MasterData.fromJson(Map<String, dynamic> json) => MasterData(
    syncedAt: _dateOrEpoch(json['syncedAt']),
    customers: _listOf(json['customers'], Customer.fromJson),
    products: _listOf(json['products'], Product.fromJson),
    priceLists: _listOf(json['priceLists'], PriceList.fromJson),
    journey: _listOf(json['journey'], JourneyStop.fromJson),
    load: LoadRequest.fromJson(
      jsonMap(json['load']) ?? const <String, dynamic>{},
    ),
    stock: _listOf(json['stock'], VanStockLine.fromJson),
    promotions: _listOf(json['promotions'], Promotion.fromJson),
    config: AppConfig.fromJson(
      jsonMap(json['config']) ?? const <String, dynamic>{},
    ),
  );

  final DateTime syncedAt;
  final List<Customer> customers;
  final List<Product> products;
  final List<PriceList> priceLists;
  final List<JourneyStop> journey;
  final LoadRequest load;
  final List<VanStockLine> stock;
  final List<Promotion> promotions;
  final AppConfig config;

  Customer customer(String id) => customers.firstWhere((c) => c.id == id);
  Product product(String id) => products.firstWhere((p) => p.id == id);
  PriceList priceList(String id) => priceLists.firstWhere((p) => p.id == id);

  double stockOf(String productId) => stock
      .where((s) => s.productId == productId)
      .fold(0.0, (a, s) => a + s.qtySaleable);

  MasterData copyWith({
    DateTime? syncedAt,
    List<Customer>? customers,
    List<JourneyStop>? journey,
    LoadRequest? load,
    List<VanStockLine>? stock,
  }) => MasterData(
    syncedAt: syncedAt ?? this.syncedAt,
    customers: customers ?? this.customers,
    products: products,
    priceLists: priceLists,
    journey: journey ?? this.journey,
    load: load ?? this.load,
    stock: stock ?? this.stock,
    promotions: promotions,
    config: config,
  );
}

class GpsFix {
  const GpsFix({
    required this.lat,
    required this.lng,
    required this.accuracyM,
    required this.mock,
    required this.locationEnabled,
    this.batteryPct = 86,
    this.networkState = '4G',
  });

  Map<String, dynamic> toJson() => {
    'lat': lat,
    'lng': lng,
    'accuracyM': accuracyM,
    'mock': mock,
    'locationEnabled': locationEnabled,
    'batteryPct': batteryPct,
    'networkState': networkState,
  };

  final double lat;
  final double lng;
  final double accuracyM;
  final bool mock;
  final bool locationEnabled;
  final int batteryPct;
  final String networkState;
}

class KpiSnapshot {
  const KpiSnapshot({
    required this.visitsDone,
    required this.visitsTotal,
    required this.invoiceCount,
    required this.invoiceTotal,
    required this.collectionTotal,
    required this.pendingApprovals,
    required this.coveragePct,
    this.reps = const [],
  });

  factory KpiSnapshot.fromJson(Map<String, dynamic> json) => KpiSnapshot(
    visitsDone: jsonInt(json['visitsDone']),
    visitsTotal: jsonInt(json['visitsTotal']),
    invoiceCount: jsonInt(json['invoiceCount']),
    invoiceTotal: jsonNumber(json['invoiceTotal']),
    collectionTotal: jsonNumber(json['collectionTotal']),
    pendingApprovals: jsonInt(json['pendingApprovals']),
    coveragePct: jsonNumber(json['coveragePct']),
    reps: _listOf(json['reps'], RepDayStats.fromJson),
  );

  final int visitsDone;
  final int visitsTotal;
  final int invoiceCount;
  final double invoiceTotal;
  final double collectionTotal;
  final int pendingApprovals;
  final double coveragePct;
  final List<RepDayStats> reps;
}

class SoldLine {
  const SoldLine({
    required this.productName,
    required this.productNameEn,
    required this.qty,
    required this.amount,
  });

  factory SoldLine.fromJson(Map<String, dynamic> json) => SoldLine(
    productName: jsonText(json['productName']),
    productNameEn: jsonText(json['productNameEn']),
    qty: jsonNumber(json['qty']),
    amount: jsonNumber(json['amount']),
  );

  final String productName;
  final String productNameEn;
  final double qty;
  final double amount;

  String label(bool isAr) => isAr ? productName : productNameEn;
}

class InventoryLineStat {
  const InventoryLineStat({
    required this.productId,
    required this.productName,
    required this.productNameEn,
    required this.qtySaleable,
    required this.qtyQuarantine,
  });

  factory InventoryLineStat.fromJson(Map<String, dynamic> json) =>
      InventoryLineStat(
        productId: jsonText(json['productId']),
        productName: jsonText(json['productName']),
        productNameEn: jsonText(json['productNameEn']),
        qtySaleable: jsonNumber(json['qtySaleable']),
        qtyQuarantine: jsonNumber(json['qtyQuarantine']),
      );

  final String productId;
  final String productName;
  final String productNameEn;
  final double qtySaleable;
  final double qtyQuarantine;

  String label(bool isAr) => isAr ? productName : productNameEn;
}

class RepDayStats {
  const RepDayStats({
    required this.userId,
    required this.name,
    required this.nameEn,
    required this.status,
    required this.visitsDone,
    required this.visitsTotal,
    required this.invoiceCount,
    required this.invoiceTotal,
    required this.collectionTotal,
    this.completedVisits = const [],
    this.pendingVisits = const [],
    this.sold = const [],
    this.currentCustomer,
    this.safeBalance = 0,
    this.inventory = const [],
    this.journeyStopCount = 0,
    this.hasSupervisorItinerary = false,
    this.itineraryBy = '',
  });

  factory RepDayStats.fromJson(Map<String, dynamic> json) => RepDayStats(
    userId: jsonText(json['userId']),
    name: jsonText(json['name']),
    nameEn: jsonText(json['nameEn']),
    status: _enumByName(RepStatus.values, json['status'], RepStatus.idle),
    visitsDone: jsonInt(json['visitsDone']),
    visitsTotal: jsonInt(json['visitsTotal']),
    invoiceCount: jsonInt(json['invoiceCount']),
    invoiceTotal: jsonNumber(json['invoiceTotal']),
    collectionTotal: jsonNumber(json['collectionTotal']),
    completedVisits: _textList(json['completedVisits']),
    pendingVisits: _textList(json['pendingVisits']),
    sold: _listOf(json['sold'], SoldLine.fromJson),
    currentCustomer: _nullableText(json['currentCustomer']),
    safeBalance: jsonNumber(json['safeBalance']),
    inventory: _listOf(json['inventory'], InventoryLineStat.fromJson),
    journeyStopCount: jsonInt(json['journeyStopCount']),
    hasSupervisorItinerary: jsonFlag(json['hasSupervisorItinerary']),
    itineraryBy: jsonText(json['itineraryBy']),
  );

  final String userId;
  final String name;
  final String nameEn;
  final RepStatus status;
  final int visitsDone;
  final int visitsTotal;
  final int invoiceCount;
  final double invoiceTotal;
  final double collectionTotal;
  final List<String> completedVisits;
  final List<String> pendingVisits;
  final List<SoldLine> sold;
  final String? currentCustomer;

  /// Cash safe derived from cash invoices + cash collections on credit.
  final double safeBalance;
  final List<InventoryLineStat> inventory;
  final int journeyStopCount;
  final bool hasSupervisorItinerary;
  final String itineraryBy;

  String label(bool isAr) => isAr ? name : nameEn;
  double get coveragePct =>
      visitsTotal == 0 ? 0 : visitsDone / visitsTotal * 100;
  double get inventoryQty => inventory.fold(0.0, (a, l) => a + l.qtySaleable);
}

class DocumentPostResult {
  const DocumentPostResult({
    this.document,
    this.needsApproval,
    this.approval,
    this.salesOrderNumber,
  });

  factory DocumentPostResult.fromJson(Map<String, dynamic> json) =>
      DocumentPostResult(
        document: _optional(json['document'], FieldDocument.fromJson),
        needsApproval: _optional(
          json['needsApproval'],
          ApprovalRequest.fromJson,
        ),
        approval: _optional(json['approval'], ApprovalRequest.fromJson),
        salesOrderNumber: _nullableText(json['salesOrderNumber']),
      );

  final FieldDocument? document;
  final ApprovalRequest? needsApproval;
  final ApprovalRequest? approval;
  final String? salesOrderNumber;
}

class ReturnPostResult {
  const ReturnPostResult({this.document, this.needsApproval});

  factory ReturnPostResult.fromJson(Map<String, dynamic> json) =>
      ReturnPostResult(
        document: _optional(json['document'], ReturnDoc.fromJson),
        needsApproval: _optional(
          json['needsApproval'],
          ApprovalRequest.fromJson,
        ),
      );

  final ReturnDoc? document;
  final ApprovalRequest? needsApproval;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.at,
    required this.audience, // salesman | supervisor
    this.titleEn,
    this.bodyEn,
    this.read = false,
    this.approvalId,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: jsonText(json['id']),
        title: jsonText(json['title']),
        body: jsonText(json['body']),
        at: _dateOrEpoch(json['at']),
        audience: jsonText(json['audience']),
        titleEn: _nullableText(json['titleEn']),
        bodyEn: _nullableText(json['bodyEn']),
        read: jsonFlag(json['read']),
        approvalId: _nullableText(json['approvalId']),
      );

  final String id;
  final String title;
  final String? titleEn;
  final String body;
  final String? bodyEn;
  final DateTime at;
  final String audience;
  final bool read;
  final String? approvalId;

  String titleOf(bool isAr) => isAr ? title : (titleEn ?? title);
  String bodyOf(bool isAr) => isAr ? body : (bodyEn ?? body);

  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    title: title,
    titleEn: titleEn,
    body: body,
    bodyEn: bodyEn,
    at: at,
    audience: audience,
    read: read ?? this.read,
    approvalId: approvalId,
  );
}

class DemoPrinter {
  const DemoPrinter({
    required this.id,
    required this.name,
    this.connected = false,
  });

  factory DemoPrinter.fromJson(Map<String, dynamic> json) => DemoPrinter(
    id: jsonText(json['id']),
    name: jsonText(json['name']),
    connected: jsonFlag(json['connected']),
  );

  final String id;
  final String name;
  final bool connected;
}
