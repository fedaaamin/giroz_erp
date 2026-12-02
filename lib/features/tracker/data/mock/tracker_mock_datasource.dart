// ignore_for_file: curly_braces_in_flow_control_structures

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/tracker/data/datasources/tracker_datasource.dart';
import 'package:giroz_erp/features/tracker/data/mock/tracker_seed_data.dart';
import 'package:giroz_erp/features/tracker/data/models/day_ledger_snapshot.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';

class TrackerMockDatasource implements TrackerDatasource {
  TrackerMockDatasource() {
    _master = seedTrackerMasterData();
    _users = seedTrackerUsers();
    _team = seedTrackerTeam(_rng);
    // No auto itinerary — supervisor picks stops (build path).
    _journeys[salesman.id] = const [];
    for (final r in _team) {
      _journeys.putIfAbsent(r.userId, () => const []);
    }
    _initEmpStocks();
    _tick = Timer.periodic(const Duration(seconds: 4), (_) => _moveTeam());
  }

  /// Demo: simulate offline (throws on every mock call).
  final ValueNotifier<bool> onlineListenable = ValueNotifier(true);

  /// Demo: treat GPS as mock location.
  final ValueNotifier<bool> simulateMockGpsListenable = ValueNotifier(false);

  /// Demo: force device-mismatch style device id suffix.
  final ValueNotifier<bool> simulateOtherDeviceListenable = ValueNotifier(
    false,
  );

  bool get online => onlineListenable.value;
  set online(bool value) => onlineListenable.value = value;

  bool get simulateMockGps => simulateMockGpsListenable.value;
  set simulateMockGps(bool value) => simulateMockGpsListenable.value = value;

  bool get simulateOtherDevice => simulateOtherDeviceListenable.value;
  set simulateOtherDevice(bool value) =>
      simulateOtherDeviceListenable.value = value;

  final _stockByUser = <String, List<VanStockLine>>{};

  void _initEmpStocks() {
    final base = [
      for (final s in _master.stock)
        VanStockLine(
          productId: s.productId,
          qtySaleable: s.qtySaleable,
          qtyQuarantine: s.qtyQuarantine,
        ),
    ];
    // After load confirm stock is filled; seed demo vans from load expected qty.
    final fromLoad = [
      for (final l in _master.load.lines)
        VanStockLine(
          productId: l.productId,
          qtySaleable: l.qtyExpected,
          qtyQuarantine: 0,
        ),
    ];
    _stockByUser[salesman.id] = List<VanStockLine>.from(base);
    for (final r in _team) {
      if (r.userId == salesman.id) continue;
      final factor = r.userId == 'u-r2'
          ? 0.85
          : r.userId == 'u-r3'
          ? 0.55
          : 0.7;
      _stockByUser[r.userId] = [
        for (final l in fromLoad)
          VanStockLine(
            productId: l.productId,
            qtySaleable: (l.qtySaleable * factor).roundToDouble(),
            qtyQuarantine: 0,
          ),
      ];
    }
    _seedEmpCash();
  }

  void _seedEmpCash() {
    final customers = _master.customers;
    final products = _master.products;
    if (customers.isEmpty || products.isEmpty) return;

    List<CartLine> linesFor(double targetTotal, int seed) {
      final p0 = products[seed % products.length];
      final p1 = products[(seed + 1) % products.length];
      final p2 = products[(seed + 2) % products.length];
      final unit0 = (40 + (seed % 5) * 8).toDouble();
      final qty0 = (2 + seed % 4).toDouble();
      final unit1 = (25 + (seed % 7) * 5).toDouble();
      final qty1 = (3 + seed % 3).toDouble();
      final restNet = (targetTotal / 1.15) - unit0 * qty0 - unit1 * qty1;
      final unit2 = restNet > 10 ? restNet : 35.0;
      return [
        CartLine(
          productId: p0.id,
          uomCode: p0.baseUom.code,
          qty: qty0,
          unitPrice: unit0,
          discountPct: 0,
          factorToBase: 1,
          vatRate: 0.15,
        ),
        CartLine(
          productId: p1.id,
          uomCode: p1.baseUom.code,
          qty: qty1,
          unitPrice: unit1,
          discountPct: 0,
          factorToBase: 1,
          vatRate: 0.15,
        ),
        CartLine(
          productId: p2.id,
          uomCode: p2.baseUom.code,
          qty: 1,
          unitPrice: unit2.clamp(10, 5000),
          discountPct: 0,
          factorToBase: 1,
          vatRate: 0.15,
        ),
      ];
    }

    void addInv({
      required String uid,
      required String customerId,
      required String erp,
      required InvoiceType type,
      required double approxTotal,
      required int seed,
      required Duration ago,
    }) {
      final lines = linesFor(approxTotal, seed);
      final net = lines.fold(0.0, (a, l) => a + l.lineNet);
      final vat = lines.fold(0.0, (a, l) => a + l.lineVat);
      final total = lines.fold(0.0, (a, l) => a + l.lineTotal);
      _invoices.add(
        FieldDocument(
          uuid: _uuid.v4(),
          type: 'invoice',
          syncStatus: SyncStatus.synced,
          erpNumber: erp,
          customerId: customerId,
          total: total,
          net: net,
          vat: vat,
          createdAt: DateTime.now().subtract(ago),
          idempotencyKey: 'seed-$erp',
          salesmanId: uid,
          invoiceType: type,
          lines: lines,
          salesOrderNumber: 'SO-${erp.replaceFirst('INV-', '')}',
        ),
      );
      final i = _master.customers.indexWhere((c) => c.id == customerId);
      if (i < 0) return;
      final c = _master.customers[i];
      _master = _master.copyWith(
        customers: [
          for (var j = 0; j < _master.customers.length; j++)
            if (j == i)
              c.copyWith(
                balance: type == InvoiceType.credit
                    ? c.balance + total
                    : c.balance,
                lastInvoiceNos: [erp, ...c.lastInvoiceNos].take(8).toList(),
                lastOrderAmount: total,
              )
            else
              _master.customers[j],
        ],
      );
    }

    // Every customer: 2 credit (collectable) + 1 cash for salesman.
    for (var i = 0; i < customers.length; i++) {
      final c = customers[i];
      final base = 800.0 + (i % 6) * 220;
      addInv(
        uid: salesman.id,
        customerId: c.id,
        erp: 'INV-S-${i + 1}A',
        type: InvoiceType.credit,
        approxTotal: base + 400,
        seed: i * 3,
        ago: Duration(hours: 5 + i % 4),
      );
      addInv(
        uid: salesman.id,
        customerId: c.id,
        erp: 'INV-S-${i + 1}B',
        type: InvoiceType.cash,
        approxTotal: base,
        seed: i * 3 + 1,
        ago: Duration(hours: 3 + i % 3),
      );
      addInv(
        uid: salesman.id,
        customerId: c.id,
        erp: 'INV-S-${i + 1}C',
        type: InvoiceType.credit,
        approxTotal: base * 0.65 + 150,
        seed: i * 3 + 2,
        ago: Duration(days: 1, hours: i % 5),
      );
    }

    // Extra invoices for other reps (KPI / safe demo).
    if (customers.length > 2) {
      addInv(
        uid: 'u-r2',
        customerId: customers[0].id,
        erp: 'INV-R2-1',
        type: InvoiceType.cash,
        approxTotal: 6200,
        seed: 11,
        ago: const Duration(hours: 2),
      );
      addInv(
        uid: 'u-r2',
        customerId: customers[1].id,
        erp: 'INV-R2-2',
        type: InvoiceType.cash,
        approxTotal: 2900,
        seed: 12,
        ago: const Duration(hours: 2),
      );
      addInv(
        uid: 'u-r2',
        customerId: customers[2].id,
        erp: 'INV-R2-CR1',
        type: InvoiceType.credit,
        approxTotal: 1800,
        seed: 13,
        ago: const Duration(hours: 3),
      );
      addInv(
        uid: 'u-r3',
        customerId: customers[3 % customers.length].id,
        erp: 'INV-R3-1',
        type: InvoiceType.cash,
        approxTotal: 1500,
        seed: 14,
        ago: const Duration(hours: 2),
      );
      addInv(
        uid: 'u-r4',
        customerId: customers[4 % customers.length].id,
        erp: 'INV-R4-1',
        type: InvoiceType.cash,
        approxTotal: 4000,
        seed: 15,
        ago: const Duration(hours: 2),
      );
      _collections.add(
        CollectionEntry(
          id: _uuid.v4(),
          customerId: customers[0].id,
          method: PaymentMethod.cash,
          amount: 2400,
          salesmanId: 'u-r4',
          receiptNo: 'RV-SEED-${_rcptSeq++}',
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
      );
    }
  }

  List<VanStockLine> _stockOf(String userId) =>
      _stockByUser[userId] ?? const <VanStockLine>[];

  void _setStock(String userId, List<VanStockLine> stock) {
    _stockByUser[userId] = stock;
    if (userId == salesman.id || userId == 'u-sales') {
      _master = _master.copyWith(stock: stock);
    }
  }

  /// Safe = cash invoices + cash collections on non-cash invoices (no double count).
  double _safeFor(String userId) {
    final uid = userId;
    var total = 0.0;
    for (final d in _invoices) {
      if (d.cancelled) continue;
      if (d.salesmanId != uid && !(uid == salesman.id && d.salesmanId.isEmpty))
        continue;
      if (d.invoiceType == InvoiceType.cash) total += d.total;
    }
    for (final c in _collections) {
      if (c.method != PaymentMethod.cash) continue;
      if (c.salesmanId != uid && !(uid == salesman.id && c.salesmanId.isEmpty))
        continue;
      if (c.invoiceId != null) {
        final inv = _invoices.where((i) => i.uuid == c.invoiceId).firstOrNull;
        if (inv != null && inv.invoiceType == InvoiceType.cash) continue;
      }
      total += c.amount;
    }
    return total;
  }

  bool _ownsDoc(String userId, String salesmanId) =>
      salesmanId == userId || (userId == salesman.id && salesmanId.isEmpty);

  /// Credit invoices that depleted van inventory (cash already in safe).
  Iterable<FieldDocument> _creditInventoryInvoices(
    String customerId, {
    String? invoiceId,
  }) => _invoices.where((d) {
    if (d.cancelled) return false;
    if (d.customerId != customerId) return false;
    if (d.invoiceType != InvoiceType.credit) return false;
    if (invoiceId != null && d.uuid != invoiceId) return false;
    return _ownsDoc(salesman.id, d.salesmanId);
  });

  /// Max collectable = credit inventory invoices − prior collections on them.
  double _collectableFromInventory(String customerId, {String? invoiceId}) {
    final invs = _creditInventoryInvoices(
      customerId,
      invoiceId: invoiceId,
    ).toList();
    if (invs.isEmpty) return 0;
    final ids = invs.map((d) => d.uuid).toSet();
    var due = invs.fold(0.0, (a, d) => a + d.total);
    for (final c in _collections) {
      if (c.customerId != customerId) continue;
      if (c.invoiceId != null) {
        if (!ids.contains(c.invoiceId)) continue;
      } else if (invoiceId != null) {
        continue;
      }
      due -= c.amount;
    }
    return max(0, due);
  }

  List<SoldLine> _inventorySoldLines(String customerId) {
    final map = <String, SoldLine>{};
    for (final d in _invoices) {
      if (d.cancelled || d.customerId != customerId) continue;
      if (!_ownsDoc(salesman.id, d.salesmanId)) continue;
      for (final l in d.lines) {
        final p = _master.product(l.productId);
        final prev = map[l.productId];
        final qty = (prev?.qty ?? 0) + l.qtyBase;
        final amount = (prev?.amount ?? 0) + l.lineTotal;
        map[l.productId] = SoldLine(
          productName: p.name,
          productNameEn: p.nameEn,
          qty: qty,
          amount: amount,
        );
      }
    }
    return map.values.toList();
  }

  double _collectionsFor(String userId) {
    var total = 0.0;
    for (final c in _collections) {
      if (!_ownsDoc(userId, c.salesmanId)) continue;
      total += c.amount;
    }
    return total;
  }

  void _syncShiftSafe() {
    if (_shift == null) return;
    final bal = _safeFor(salesman.id);
    _shift = _shift!.copyWith(cashInHand: bal, cashExpected: bal);
  }

  List<InventoryLineStat> _inventoryStats(String userId) {
    final stock = _stockOf(userId);
    return [
      for (final s in stock)
        if (s.qtySaleable > 0 || s.qtyQuarantine > 0)
          InventoryLineStat(
            productId: s.productId,
            productName: _master.product(s.productId).name,
            productNameEn: _master.product(s.productId).nameEn,
            qtySaleable: s.qtySaleable,
            qtyQuarantine: s.qtyQuarantine,
          ),
    ];
  }

  final _uuid = const Uuid();
  final _rng = Random();
  late MasterData _master;
  late List<TrackerUserAccount> _users;
  late List<RepPosition> _team;

  final _invoices = <FieldDocument>[];
  final _collections = <CollectionEntry>[];
  final _cheques = <ChequeReceipt>[];
  final _transfers = <BankTransferDeclaration>[];
  final _returns = <ReturnDoc>[];
  final _approvals = <ApprovalRequest>[];
  final _visits = <Visit>[];
  final _idempotency = <String, FieldDocument>{};
  final _approvalWatchers = <String, StreamController<ApprovalRequest>>{};
  final _teamCtrl = StreamController<List<RepPosition>>.broadcast();
  final _notifCtrl = StreamController<List<AppNotification>>.broadcast();
  final _assignedCtrl = StreamController<List<AssignedTask>>.broadcast();
  final _journeyCtrl =
      StreamController<Map<String, List<JourneyStop>>>.broadcast();
  final _notifs = <AppNotification>[];
  final _assignedTasks = <AssignedTask>[];
  final _journeys = <String, List<JourneyStop>>{};

  /// userId → supervisor who last built/edited itinerary.
  final _supervisorJourneyMeta = <String, ({String by, DateTime at})>{};
  final _forcedOut = <String>{};
  var _printers = const [
    DemoPrinter(id: 'xp-p810', name: 'XP-P810 · عربية 3'),
    DemoPrinter(id: 'giroz-van', name: 'Giroz Van BT-80'),
  ];
  Timer? _tick;

  Shift? _shift;
  int _invSeq = 10501;
  int _rcptSeq = 8801;
  int _cnSeq = 301;
  int _trfSeq = 701;
  int _soSeq = 4401;

  void dispose() {
    _tick?.cancel();
    _teamCtrl.close();
    _notifCtrl.close();
    _assignedCtrl.close();
    _journeyCtrl.close();
    for (final c in _approvalWatchers.values) {
      c.close();
    }
  }

  void _emitJourneys() {
    if (!_journeyCtrl.isClosed) {
      _journeyCtrl.add({
        for (final e in _journeys.entries)
          e.key: List<JourneyStop>.unmodifiable(e.value),
      });
    }
  }

  void _setJourneyStopStatus(
    String userId,
    String customerId,
    VisitStatus status,
  ) {
    final current = List<JourneyStop>.from(_journeys[userId] ?? const []);
    if (current.isEmpty && _master.journey.isEmpty) return;
    final source = current.isNotEmpty
        ? current
        : List<JourneyStop>.from(_master.journey);
    final updated = [
      for (final s in source)
        s.customerId == customerId ? s.copyWith(status: status) : s,
    ];
    _journeys[userId] = updated;
    if (userId == salesman.id || userId == 'u-sales') {
      _master = _master.copyWith(journey: updated, syncedAt: DateTime.now());
    }
    _emitJourneys();
  }

  /// Simulates network latency so loading states stay visible.
  Future<void> _io([int ms = 420]) async {
    await Future<void>.delayed(Duration(milliseconds: ms));
    if (!online) {
      throw const ApiException(message: 'No connection', statusCode: 0);
    }
  }

  /// The mock only knows seeded reps. Any other (real Giroz) user id acts as the
  /// seeded salesman so stock, journey and tasks line up for the logged-in user.
  String _mockUserId(String userId) {
    final isSeededRep = _team.any((rep) => rep.userId == userId);
    return isSeededRep ? userId : salesman.id;
  }

  void _push({
    required String audience,
    required String title,
    required String body,
    String? titleEn,
    String? bodyEn,
    String? approvalId,
  }) {
    _notifs.insert(
      0,
      AppNotification(
        id: _uuid.v4(),
        title: title,
        titleEn: titleEn,
        body: body,
        bodyEn: bodyEn,
        at: DateTime.now(),
        audience: audience,
        approvalId: approvalId,
      ),
    );
    if (!_notifCtrl.isClosed) _notifCtrl.add(List.unmodifiable(_notifs));
  }

  double _haversine(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371000.0;
    final p1 = lat1 * pi / 180;
    final p2 = lat2 * pi / 180;
    final dp = (lat2 - lat1) * pi / 180;
    final dl = (lon2 - lon1) * pi / 180;
    final a =
        sin(dp / 2) * sin(dp / 2) +
        cos(p1) * cos(p2) * sin(dl / 2) * sin(dl / 2);
    return 2 * r * atan2(sqrt(a), sqrt(1 - a));
  }

  void _moveTeam() {
    _team = [
      for (final r in _team)
        RepPosition(
          userId: r.userId,
          name: r.name,
          nameEn: r.nameEn,
          lat: r.lat + (_rng.nextDouble() - 0.5) * 0.0015,
          lng: r.lng + (_rng.nextDouble() - 0.5) * 0.0015,
          updatedAt: DateTime.now(),
          status: r.status,
          customerName: r.customerName,
        ),
    ];
    if (!_teamCtrl.isClosed) _teamCtrl.add(_team);
  }

  TrackerUserAccount get salesman =>
      _users.firstWhere((u) => u.role == TrackerFieldRole.salesman);

  /// Current in-memory shift (mock only, not part of the datasource contract).
  Shift? get shift => _shift;

  @override
  Future<void> registerDevice({
    required String userId,
    required String deviceId,
  }) async {
    await _io(200);
    // Demo only — other-device toggle tags the id like field_force mock.
    if (simulateOtherDevice) {
      debugPrint('Tracker mock: other-device sim for $deviceId-other');
    }
  }

  @override
  Future<DayLedgerSnapshot> pullDayLedger() async {
    await _io(200);
    final uid = salesman.id;
    return DayLedgerSnapshot(
      invoices: [
        for (final document in _invoices)
          if (_ownsDoc(uid, document.salesmanId)) document,
      ],
      collections: [
        for (final entry in _collections)
          if (entry.salesmanId == uid || entry.salesmanId.isEmpty) entry,
      ],
      cheques: List<ChequeReceipt>.from(_cheques),
    );
  }

  @override
  Future<MasterData> pullToday() async {
    await _io(1100);
    final liveJourney = _journeys[salesman.id] ?? const <JourneyStop>[];
    final liveStock = _stockOf(salesman.id);
    _master = _master.copyWith(
      journey: List<JourneyStop>.from(liveJourney),
      stock: List<VanStockLine>.from(
        liveStock.isEmpty ? _master.stock : liveStock,
      ),
      syncedAt: DateTime.now(),
    );
    _shift ??= Shift(
      id: 'shift-${DateTime.now().toIso8601String().substring(0, 10)}',
      userId: salesman.id,
      startedAt: DateTime.now(),
      attendanceDone: false,
      checklistDone: false,
      loadConfirmed: _master.load.confirmed,
      settled: false,
      cashExpected: 0,
      cashDeclared: 0,
      cashInHand: 0,
    );
    _syncShiftSafe();
    return _master;
  }

  @override
  Future<Shift> attendanceCheckIn({
    required String shiftId,
    required GpsFix gps,
  }) async {
    await _io();
    if (!gps.locationEnabled) {
      throw const ApiException(message: 'Location services are off');
    }
    _shift = (_shift ?? _mustShift()).copyWith(
      attendanceDone: true,
      attendanceLat: gps.lat,
      attendanceLng: gps.lng,
    );
    return _shift!;
  }

  Shift _mustShift() =>
      _shift ??
      Shift(
        id: 'shift-open',
        userId: salesman.id,
        startedAt: DateTime.now(),
        attendanceDone: false,
        checklistDone: false,
        loadConfirmed: false,
        settled: false,
        cashExpected: 0,
        cashDeclared: 0,
        cashInHand: 0,
      );

  @override
  Future<Shift> completeChecklist(String shiftId) async {
    await _io(280);
    _shift = _mustShift().copyWith(checklistDone: true);
    return _shift!;
  }

  @override
  Future<LoadRequest> confirmLoad({
    required String loadId,
    required List<LoadLine> lines,
  }) async {
    await _io(700);
    final transferNo = 'ST-${_trfSeq++}';
    final stock = [
      for (final line in lines)
        VanStockLine(
          productId: line.productId,
          qtySaleable: line.qtyConfirmed,
          qtyQuarantine: 0,
        ),
    ];
    final load = LoadRequest(
      id: loadId,
      confirmed: true,
      lines: lines,
      erpTransferNo: transferNo,
    );
    _master = _master.copyWith(load: load, stock: stock);
    _setStock(salesman.id, stock);
    _shift = _mustShift().copyWith(loadConfirmed: true);
    _syncShiftSafe();
    return load;
  }

  void _ensureVanLoaded() {
    if (_master.load.confirmed) return;
    final lines = [
      for (final line in _master.load.lines)
        line.copyWith(qtyConfirmed: line.qtyExpected),
    ];
    final stock = [
      for (final line in lines)
        VanStockLine(
          productId: line.productId,
          qtySaleable: line.qtyConfirmed,
          qtyQuarantine: 0,
        ),
    ];
    _master = _master.copyWith(
      load: LoadRequest(
        id: _master.load.id,
        confirmed: true,
        lines: lines,
        erpTransferNo: 'ST-${_trfSeq++}',
      ),
      stock: stock,
    );
    _setStock(salesman.id, stock);
    if (_shift != null) {
      _shift = _shift!.copyWith(loadConfirmed: true);
    }
  }

  @override
  Future<Visit> checkInVisit({
    required String customerId,
    required String shiftId,
    required GpsFix gps,
    String? outsideReason,
  }) async {
    await _io();
    if (!gps.locationEnabled) {
      throw const ApiException(message: 'Location services are off');
    }
    final mock = gps.mock;
    if (mock && _master.config.blockMockLocation) {
      _approvals.add(
        ApprovalRequest(
          id: _uuid.v4(),
          type: ApprovalType.creditOverride,
          status: ApprovalStatus.pending,
          salesmanId: salesman.id,
          salesmanName: salesman.displayName,
          customerId: customerId,
          customerName: _master.customer(customerId).name,
          summary: 'تنبيه احتيال: موقع وهمي عند محاولة تسجيل زيارة',
          createdAt: DateTime.now(),
          amount: 0,
        ),
      );
      throw const ApiException(
        message:
            'Mock location detected — check-in blocked and supervisor alerted',
      );
    }
    final c = _master.customer(customerId);
    final distance = _haversine(gps.lat, gps.lng, c.lat, c.lng);
    if (distance > c.geofenceRadiusM &&
        (outsideReason == null || outsideReason.trim().isEmpty)) {
      throw ApiException(
        message: 'Outside geofence (${distance.round()} m) — reason required',
      );
    }
    final visit = Visit(
      uuid: _uuid.v4(),
      customerId: customerId,
      shiftId: shiftId,
      checkInAt: DateTime.now(),
      lat: gps.lat,
      lng: gps.lng,
      accuracyM: gps.accuracyM,
      distanceM: distance,
      batteryPct: gps.batteryPct,
      networkState: gps.networkState,
      mockLocation: mock,
      outsideReason: outsideReason,
      tasks: _visitTasksForCustomer(customerId),
    );
    _visits.add(visit);
    _setJourneyStopStatus(salesman.id, customerId, VisitStatus.checkedIn);
    return visit;
  }

  @override
  Future<Visit> checkOutVisit(
    String visitUuid, {
    GpsFix? gps,
    String? outsideReason,
  }) async {
    await _io();
    final i = _visits.indexWhere((v) => v.uuid == visitUuid);
    if (i < 0) throw const ApiException(message: 'Visit not found');
    final v = _visits[i];
    if (v.isClosed)
      throw const ApiException(message: 'Visit is closed and cannot be edited');
    if (!v.tasksComplete) {
      throw const ApiException(
        message: 'Complete mandatory tasks before ending the visit',
      );
    }
    if (gps != null) {
      if (!gps.locationEnabled) {
        throw const ApiException(message: 'Location services are off');
      }
      final mock = gps.mock;
      if (mock && _master.config.blockMockLocation) {
        throw const ApiException(
          message: 'Mock location detected — check-out blocked',
        );
      }
      final c = _master.customer(v.customerId);
      final distance = _haversine(gps.lat, gps.lng, c.lat, c.lng);
      final reason = (outsideReason ?? v.outsideReason)?.trim();
      if (distance > c.geofenceRadiusM && (reason == null || reason.isEmpty)) {
        throw ApiException(
          message:
              'Outside geofence on check-out (${distance.round()} m) — reason required',
        );
      }
    }
    final closed = v.copyWith(
      checkOutAt: DateTime.now(),
      outsideReason: outsideReason ?? v.outsideReason,
    );
    _visits[i] = closed;
    _setJourneyStopStatus(salesman.id, v.customerId, VisitStatus.completed);
    // Complete related assigned / itinerary tasks for this stop.
    _syncAssignedFromVisitTasks(closed.tasks);
    var assignedChanged = false;
    for (var ai = 0; ai < _assignedTasks.length; ai++) {
      final a = _assignedTasks[ai];
      if (a.done || a.customerId != v.customerId) continue;
      if (!a.fromItinerary) continue;
      _assignedTasks[ai] = a.copyWith(done: true);
      assignedChanged = true;
    }
    if (assignedChanged) _emitAssigned();
    return closed;
  }

  @override
  Future<Visit> updateVisitTasks(
    String visitUuid,
    List<VisitTask> tasks,
  ) async {
    await _io(180);
    final i = _visits.indexWhere((v) => v.uuid == visitUuid);
    if (i < 0) throw const ApiException(message: 'Visit not found');
    if (_visits[i].isClosed)
      throw const ApiException(message: 'Visit is closed and cannot be edited');
    _visits[i] = _visits[i].copyWith(tasks: tasks);
    _syncAssignedFromVisitTasks(tasks);
    return _visits[i];
  }

  /// Visit checklist = real assigned / itinerary stop tasks.
  /// Route-only stops (no checklist) → empty list so salesman can just start the visit.
  List<VisitTask> _visitTasksForCustomer(String customerId) {
    final assigned = _assignedTasks.where((t) {
      if (t.done) return false;
      if (t.userId != salesman.id && t.userId != 'u-sales') return false;
      return t.customerId == customerId;
    }).toList();

    bool isRoutePlaceholder(TaskChecklistItem c) => c.id == 'route_visit';

    final out = <VisitTask>[];
    for (final t in assigned) {
      if (t.fromItinerary) {
        final real = t.checklist.where((c) => !isRoutePlaceholder(c)).toList();
        if (real.isEmpty) continue; // route stop without real tasks
        for (final c in real) {
          out.add(
            VisitTask(
              id: '${t.id}__${c.id}',
              title: c.title,
              done: false,
              kind: c.kind,
            ),
          );
        }
        continue;
      }
      if (t.checklist.isEmpty) {
        out.add(VisitTask(id: t.id, title: t.title, done: false, kind: t.kind));
        continue;
      }
      for (final c in t.checklist) {
        out.add(
          VisitTask(
            id: '${t.id}__${c.id}',
            title: c.title,
            done: false,
            kind: c.kind,
          ),
        );
      }
    }
    if (out.isNotEmpty) return out;

    final journeyStop = (_journeys[salesman.id] ?? const <JourneyStop>[])
        .where((s) => s.customerId == customerId)
        .firstOrNull;
    if (journeyStop != null) {
      if (journeyStop.checklist.isEmpty) return const [];
      return [
        for (final c in journeyStop.checklist)
          if (!isRoutePlaceholder(c))
            VisitTask(
              id: 'itin__${customerId}__${c.id}',
              title: c.title,
              done: false,
              kind: c.kind,
            ),
      ];
    }

    try {
      final suggested = _master.customer(customerId).suggestedTasks;
      if (suggested.isNotEmpty) {
        return [
          for (final c in suggested)
            VisitTask(
              id: 'cust__${c.id}',
              title: c.title,
              done: false,
              kind: c.kind,
            ),
        ];
      }
    } catch (_) {}
    return const [
      VisitTask(
        id: 't1',
        title: 'جرد الرفوف',
        titleEn: 'Shelf count',
        done: false,
        kind: VisitTaskKind.shelf,
      ),
      VisitTask(
        id: 't2',
        title: 'تصوير',
        titleEn: 'Photo',
        done: false,
        kind: VisitTaskKind.photo,
      ),
      VisitTask(
        id: 't3',
        title: 'رفع ملف',
        titleEn: 'Upload file',
        done: false,
        kind: VisitTaskKind.file,
      ),
      VisitTask(
        id: 't4',
        title: 'تحصيل طلبية',
        titleEn: 'Collect order',
        done: false,
      ),
      VisitTask(
        id: 't5',
        title: 'تحصيل مبالغ',
        titleEn: 'Collect payments',
        done: false,
      ),
      VisitTask(
        id: 't6',
        title: 'مراجعة العروض',
        titleEn: 'Review promotions',
        done: false,
      ),
    ];
  }

  void _syncAssignedFromVisitTasks(List<VisitTask> tasks) {
    var changed = false;
    for (var i = 0; i < _assignedTasks.length; i++) {
      final a = _assignedTasks[i];
      if (a.done) continue;
      final ids = a.checklist.isEmpty
          ? <String>[a.id]
          : [for (final c in a.checklist) '${a.id}__${c.id}'];
      final related = tasks.where((t) => ids.contains(t.id)).toList();
      if (related.isEmpty) continue;
      if (related.every((t) => t.done)) {
        _assignedTasks[i] = a.copyWith(done: true);
        changed = true;
      }
    }
    if (changed) _emitAssigned();
  }

  @override
  Future<void> pingLocation(LocationPing ping) async {
    await _io(0);
    final repId = _mockUserId(ping.userId);
    if (_forcedOut.contains(repId)) {
      throw const ApiException(
        message: 'Session ended by admin',
        statusCode: 401,
      );
    }
    if (simulateMockGps) {
      debugPrint('Tracker mock: mock GPS ping for $repId');
    }
    _team = [
      for (final r in _team)
        r.userId == repId
            ? RepPosition(
                userId: r.userId,
                name: r.name,
                nameEn: r.nameEn,
                lat: ping.lat,
                lng: ping.lng,
                updatedAt: ping.at,
                status: ping.status,
                customerName: r.customerName,
              )
            : r,
    ];
  }

  @override
  Future<DocumentPostResult> postDocument({
    required String idempotencyKey,
    required String type,
    required String customerId,
    required String? visitId,
    required Cart cart,
    required String salesmanId,
  }) async {
    await _io(650);
    if (_idempotency.containsKey(idempotencyKey)) {
      return DocumentPostResult(document: _idempotency[idempotencyKey]);
    }
    _ensureVanLoaded();
    final user = _users.firstWhere(
      (u) => u.id == salesmanId,
      orElse: () => salesman,
    );
    if (cart.maxDiscountPct > user.discountCeilingPct) {
      final existing = _approvals.cast<ApprovalRequest?>().firstWhere(
        (a) =>
            a!.type == ApprovalType.discount &&
            a.customerId == customerId &&
            a.status == ApprovalStatus.pending,
        orElse: () => null,
      );
      if (existing == null || existing.status != ApprovalStatus.approved) {
        if (existing == null) {
          final req = ApprovalRequest(
            id: _uuid.v4(),
            type: ApprovalType.discount,
            status: ApprovalStatus.pending,
            salesmanId: salesmanId,
            salesmanName: user.displayName,
            customerId: customerId,
            customerName: _master.customer(customerId).name,
            summary:
                'خصم ${cart.maxDiscountPct.toStringAsFixed(1)}٪ أعلى من سقف ${user.discountCeilingPct.toStringAsFixed(0)}٪',
            createdAt: DateTime.now(),
            amount: cart.discount,
          );
          _approvals.add(req);
          _push(
            audience: 'supervisor',
            title: 'طلب تخفيض',
            titleEn: 'Discount request',
            body: req.summary,
            bodyEn: req.summary,
            approvalId: req.id,
          );
          return DocumentPostResult(needsApproval: req);
        }
        return DocumentPostResult(needsApproval: existing);
      }
    }

    final customer = _master.customer(customerId);
    final isCredit = cart.invoiceType == InvoiceType.credit;
    if (isCredit && customer.balance + cart.total > customer.creditLimit) {
      final approved = _approvals.any(
        (a) =>
            a.type == ApprovalType.creditOverride &&
            a.customerId == customerId &&
            a.status == ApprovalStatus.approved,
      );
      if (!approved) {
        var pending = _approvals.cast<ApprovalRequest?>().firstWhere(
          (a) =>
              a!.type == ApprovalType.creditOverride &&
              a.customerId == customerId &&
              a.status == ApprovalStatus.pending,
          orElse: () => null,
        );
        pending ??= ApprovalRequest(
          id: _uuid.v4(),
          type: ApprovalType.creditOverride,
          status: ApprovalStatus.pending,
          salesmanId: salesmanId,
          salesmanName: user.displayName,
          customerId: customerId,
          customerName: customer.name,
          summary:
              'فاتورة ${cart.total.toStringAsFixed(2)} تتجاوز حد الائتمان ${customer.creditLimit.toStringAsFixed(0)} — الرصيد الحالي ${customer.balance.toStringAsFixed(0)}',
          createdAt: DateTime.now(),
          amount: cart.total,
        );
        if (!_approvals.any((a) => a.id == pending!.id)) {
          _approvals.add(pending);
          _push(
            audience: 'supervisor',
            title: 'طلب تجاوز ائتمان',
            titleEn: 'Credit override request',
            body: pending.summary,
            bodyEn: pending.summary,
            approvalId: pending.id,
          );
        }
        return DocumentPostResult(needsApproval: pending);
      }
    }

    final uid = user.id;
    final nextStock = [
      for (final s in _stockOf(uid))
        s.copyWith(
          qtySaleable:
              (s.qtySaleable -
                      cart.lines
                          .where((l) => l.productId == s.productId)
                          .fold(0.0, (a, l) => a + l.qtyBase))
                  .clamp(0, 999999),
        ),
    ];
    _setStock(uid, nextStock);

    if (isCredit) {
      _master = _master.copyWith(
        customers: [
          for (final c in _master.customers)
            if (c.id == customerId)
              c.copyWith(
                balance: c.balance + cart.total,
                lastOrderAmount: cart.total,
              )
            else
              c,
        ],
      );
    }

    final soNo = 'SO-${_soSeq++}';
    final doc = FieldDocument(
      uuid: _uuid.v4(),
      type: type == 'debit_note' ? 'debit_note' : 'invoice',
      syncStatus: SyncStatus.synced,
      erpNumber: type == 'debit_note' ? 'DN-${_invSeq++}' : 'INV-${_invSeq++}',
      customerId: customerId,
      visitId: visitId,
      total: cart.total,
      net: cart.net,
      vat: cart.vat,
      createdAt: DateTime.now(),
      idempotencyKey: idempotencyKey,
      lines: cart.lines,
      note: cart.note,
      salesOrderNumber: soNo,
      salesmanId: uid,
      invoiceType: cart.invoiceType,
    );
    _invoices.add(doc);
    _idempotency[idempotencyKey] = doc;
    _master = _master.copyWith(
      customers: [
        for (final c in _master.customers)
          if (c.id == customerId)
            c.copyWith(
              lastOrderAmount: cart.total,
              lastInvoiceNos: [
                doc.erpNumber,
                ...c.lastInvoiceNos,
              ].take(8).toList(),
            )
          else
            c,
      ],
    );
    _syncShiftSafe();
    return DocumentPostResult(document: doc, salesOrderNumber: soNo);
  }

  @override
  Future<FieldDocument> cancelInvoice({
    required String invoiceUuid,
    required String reason,
  }) async {
    await _io();
    final i = _invoices.indexWhere((d) => d.uuid == invoiceUuid);
    if (i < 0) throw const ApiException(message: 'Invoice not found');
    final doc = _invoices[i];
    Visit? visit;
    for (final v in _visits) {
      if (v.uuid == doc.visitId) {
        visit = v;
        break;
      }
    }
    if (visit != null && visit.isClosed) {
      throw const ApiException(
        message: 'Cannot cancel invoice after visit ends',
      );
    }
    // restore stock for invoice owner
    final uid = doc.salesmanId.isEmpty ? salesman.id : doc.salesmanId;
    final restored = [
      for (final s in _stockOf(uid))
        s.copyWith(
          qtySaleable:
              s.qtySaleable +
              doc.lines
                  .where((l) => l.productId == s.productId)
                  .fold(0.0, (a, l) => a + l.qtyBase),
        ),
    ];
    _setStock(uid, restored);
    _invoices[i] = doc.copyWith(cancelled: true);
    _syncShiftSafe();
    return _invoices[i];
  }

  @override
  Future<CollectionEntry> postCollection({
    required String customerId,
    required PaymentMethod method,
    required double amount,
    String? invoiceId,
    ChequeReceipt? cheque,
    BankTransferDeclaration? transfer,
  }) async {
    await _io(500);
    if (amount <= 0) throw const ApiException(message: 'Invalid amount');
    final invId = (invoiceId == null || invoiceId.isEmpty) ? null : invoiceId;
    if (invId != null) {
      final inv = _invoices.where((i) => i.uuid == invId).firstOrNull;
      if (inv == null || inv.cancelled) {
        throw const ApiException(message: 'Invoice not found');
      }
      if (inv.customerId != customerId) {
        throw const ApiException(
          message: 'Invoice does not belong to this customer',
        );
      }
      if (inv.invoiceType == InvoiceType.cash) {
        throw const ApiException(
          message: 'Cash invoice — amount already in till',
        );
      }
      final due = _collectableFromInventory(customerId, invoiceId: invId);
      if (due <= 0.001) {
        throw const ApiException(message: 'Nothing left on this invoice');
      }
      if (amount - due > 0.01) {
        throw ApiException(
          message:
              'Amount exceeds invoice remainder (${due.toStringAsFixed(2)})',
        );
      }
    } else {
      final customer = _master.customers
          .where((c) => c.id == customerId)
          .firstOrNull;
      if (customer == null) {
        throw const ApiException(message: 'Customer not found');
      }
      final due = max(customer.balance, _collectableFromInventory(customerId));
      if (due <= 0.001) {
        throw const ApiException(
          message: 'Nothing left to collect for this customer',
        );
      }
      if (amount - due > 0.01) {
        throw ApiException(
          message: 'Amount exceeds remainder (${due.toStringAsFixed(2)})',
        );
      }
    }
    String? chequeId;
    String? transferId;
    if (cheque != null) {
      _cheques.add(cheque);
      chequeId = cheque.id;
    }
    if (transfer != null) {
      _transfers.add(transfer);
      transferId = transfer.id;
    }
    _master = _master.copyWith(
      customers: [
        for (final c in _master.customers)
          if (c.id == customerId)
            c.copyWith(balance: max(0, c.balance - amount))
          else
            c,
      ],
    );
    final entry = CollectionEntry(
      id: _uuid.v4(),
      customerId: customerId,
      method: method,
      amount: amount,
      salesmanId: salesman.id,
      receiptNo: 'RV-${_rcptSeq++}',
      createdAt: DateTime.now(),
      invoiceId: invId,
      chequeId: chequeId,
      transferId: transferId,
    );
    _collections.add(entry);
    // Cash collections feed emp safe (shift cashInHand).
    _syncShiftSafe();
    return entry;
  }

  double safeBalanceFor(String userId) => _safeFor(userId);

  /// Cash invoices that feed the safe (for Safe tab breakdown).
  List<FieldDocument> cashInvoicesForSafe(String userId) => [
    for (final d in _invoices)
      if (!d.cancelled &&
          d.invoiceType == InvoiceType.cash &&
          _ownsDoc(userId, d.salesmanId))
        d,
  ];

  /// Cash collections on credit invoices that feed the safe.
  List<CollectionEntry> cashCollectionsForSafe(String userId) => [
    for (final c in _collections)
      if (c.method == PaymentMethod.cash && _ownsDoc(userId, c.salesmanId))
        if (c.invoiceId == null ||
            (_invoices
                    .where((i) => i.uuid == c.invoiceId)
                    .firstOrNull
                    ?.invoiceType !=
                InvoiceType.cash))
          c,
  ];

  double collectableFromInventory(String customerId, {String? invoiceId}) =>
      _collectableFromInventory(customerId, invoiceId: invoiceId);

  List<SoldLine> inventorySoldForCustomer(String customerId) =>
      _inventorySoldLines(customerId);

  /// Open credit invoices with remaining balance for collection picker.
  List<({FieldDocument invoice, double remaining})> openInvoicesForCollection(
    String customerId,
  ) {
    final out = <({FieldDocument invoice, double remaining})>[];
    for (final d in _creditInventoryInvoices(customerId)) {
      final rem = _collectableFromInventory(customerId, invoiceId: d.uuid);
      if (rem > 0.001) out.add((invoice: d, remaining: rem));
    }
    out.sort((a, b) => b.invoice.createdAt.compareTo(a.invoice.createdAt));
    return out;
  }

  /// All open credit invoices for salesman (end-of-day settlement).
  List<({FieldDocument invoice, double remaining, String customerName})>
  openInvoicesForSettlement(String userId) {
    final out =
        <({FieldDocument invoice, double remaining, String customerName})>[];
    for (final d in _invoices) {
      if (d.cancelled || d.invoiceType != InvoiceType.credit) continue;
      if (!_ownsDoc(userId, d.salesmanId)) continue;
      final rem = _collectableFromInventory(d.customerId, invoiceId: d.uuid);
      if (rem <= 0.001) continue;
      String custName = d.customerId;
      try {
        custName = _master.customer(d.customerId).name;
      } catch (_) {}
      out.add((invoice: d, remaining: rem, customerName: custName));
    }
    out.sort((a, b) => b.invoice.createdAt.compareTo(a.invoice.createdAt));
    return out;
  }

  @override
  Future<ReturnPostResult> postReturn({
    required String customerId,
    required String originalInvoiceId,
    required List<ReturnLine> lines,
    required String salesmanId,
    required String salesmanName,
  }) async {
    await _io(550);
    final needsApprove = lines.any(
      (l) =>
          l.disposition == ReturnDisposition.quarantine ||
          l.reason == 'damaged' ||
          l.reason == 'expired',
    );
    if (needsApprove) {
      final approved = _approvals.any(
        (a) =>
            a.type == ApprovalType.returnApproval &&
            a.customerId == customerId &&
            a.status == ApprovalStatus.approved,
      );
      if (!approved) {
        var pending = _approvals.cast<ApprovalRequest?>().firstWhere(
          (a) =>
              a!.type == ApprovalType.returnApproval &&
              a.customerId == customerId &&
              a.status == ApprovalStatus.pending,
          orElse: () => null,
        );
        pending ??= ApprovalRequest(
          id: _uuid.v4(),
          type: ApprovalType.returnApproval,
          status: ApprovalStatus.pending,
          salesmanId: salesmanId,
          salesmanName: salesmanName,
          customerId: customerId,
          customerName: _master.customer(customerId).name,
          summary: 'مرتجع يحتاج موافقة المشرف',
          createdAt: DateTime.now(),
        );
        if (!_approvals.any((a) => a.id == pending!.id)) {
          _approvals.add(pending);
          _push(
            audience: 'supervisor',
            title: 'طلب مرتجع',
            titleEn: 'Return request',
            body: pending.summary,
            bodyEn: pending.summary,
            approvalId: pending.id,
          );
        }
        return ReturnPostResult(needsApproval: pending);
      }
    }
    _master = _master.copyWith(
      stock: [
        for (final s in _master.stock)
          s.copyWith(
            qtySaleable:
                s.qtySaleable +
                lines
                    .where(
                      (l) =>
                          l.productId == s.productId &&
                          l.disposition == ReturnDisposition.saleable,
                    )
                    .fold(0.0, (a, l) => a + l.qtyBase),
            qtyQuarantine:
                s.qtyQuarantine +
                lines
                    .where(
                      (l) =>
                          l.productId == s.productId &&
                          l.disposition == ReturnDisposition.quarantine,
                    )
                    .fold(0.0, (a, l) => a + l.qtyBase),
          ),
      ],
    );
    final doc = ReturnDoc(
      id: _uuid.v4(),
      customerId: customerId,
      originalInvoiceId: originalInvoiceId,
      lines: lines,
      createdAt: DateTime.now(),
      erpCreditNote: 'CN-${_cnSeq++}',
    );
    _returns.add(doc);
    return ReturnPostResult(document: doc);
  }

  @override
  Future<FieldDocument> postReplacement({
    required String invoiceUuid,
    required List<ReplacementSwap> swaps,
  }) async {
    await _io(500);
    if (swaps.isEmpty)
      throw const ApiException(message: 'Add a replacement line');
    final i = _invoices.indexWhere((d) => d.uuid == invoiceUuid);
    if (i < 0) throw const ApiException(message: 'Invoice not found');
    final doc = _invoices[i];
    if (doc.cancelled)
      throw const ApiException(message: 'Invoice is cancelled');
    if (doc.lines.isEmpty)
      throw const ApiException(message: 'Invoice has no lines');

    final lines = List<CartLine>.from(doc.lines);
    var priceDiff = 0.0;
    final uid = doc.salesmanId.isEmpty ? salesman.id : doc.salesmanId;
    var stock = List<VanStockLine>.from(_stockOf(uid));

    for (final swap in swaps) {
      if (swap.qty <= 0) continue;
      if (swap.outProductId == swap.inProductId) {
        throw const ApiException(
          message: 'Pick a different SKU for replacement',
        );
      }
      final outIdx = lines.indexWhere((l) => l.productId == swap.outProductId);
      if (outIdx < 0) throw const ApiException(message: 'SKU not on invoice');
      final outLine = lines[outIdx];
      if (outLine.qtyBase + 0.001 < swap.qty) {
        throw ApiException(
          message: 'Qty exceeds invoice available (${outLine.qtyBase})',
        );
      }
      final stockIn = stock
          .where((s) => s.productId == swap.inProductId)
          .firstOrNull;
      if (stockIn == null || stockIn.qtySaleable + 0.001 < swap.qty) {
        throw const ApiException(
          message: 'Insufficient stock for replacement SKU',
        );
      }

      final outUnit = outLine.unitPrice;
      final customer = _master.customer(doc.customerId);
      final list = _master.priceList(customer.priceListId);
      final inProduct = _master.product(swap.inProductId);
      final inUnit = list.priceOf(swap.inProductId);
      final outValue = outUnit * swap.qty;
      final inValue = inUnit * swap.qty;
      priceDiff += inValue - outValue;

      final newInLine = CartLine(
        productId: swap.inProductId,
        uomCode: inProduct.baseUom.code,
        qty: swap.qty,
        unitPrice: inUnit,
        discountPct: 0,
        vatRate: outLine.vatRate,
        factorToBase: 1,
      );
      final leftQty = outLine.qty - swap.qty / outLine.factorToBase;
      final existingIn = lines.indexWhere(
        (l) => l.productId == swap.inProductId,
      );

      if (leftQty <= 0.001) {
        // Full swap: new item takes the exact slot of the old one (never both).
        if (existingIn >= 0 && existingIn != outIdx) {
          lines.removeAt(outIdx);
          final idx = existingIn > outIdx ? existingIn - 1 : existingIn;
          final cur = lines[idx];
          lines[idx] = cur.copyWith(qty: cur.qty + swap.qty / cur.factorToBase);
        } else {
          lines[outIdx] = newInLine;
        }
      } else {
        lines[outIdx] = outLine.copyWith(qty: leftQty);
        if (existingIn >= 0) {
          final cur = lines[existingIn];
          lines[existingIn] = cur.copyWith(
            qty: cur.qty + swap.qty / cur.factorToBase,
          );
        } else {
          lines.insert(outIdx + 1, newInLine);
        }
      }

      // Stock: return out, issue in.
      stock = [
        for (final s in stock)
          if (s.productId == swap.outProductId)
            s.copyWith(qtySaleable: s.qtySaleable + swap.qty)
          else if (s.productId == swap.inProductId)
            s.copyWith(qtySaleable: (s.qtySaleable - swap.qty).clamp(0, 999999))
          else
            s,
      ];
    }

    if (lines.isEmpty) {
      throw const ApiException(
        message: 'Cannot empty the invoice via replacement',
      );
    }

    final net = lines.fold(0.0, (a, l) => a + l.lineNet);
    final vat = lines.fold(0.0, (a, l) => a + l.lineVat);
    final total = lines.fold(0.0, (a, l) => a + l.lineTotal);
    final noteBit = 'استبدال · فرق ${priceDiff.toStringAsFixed(2)}';
    final updated = doc.copyWith(
      lines: lines,
      net: net,
      vat: vat,
      total: total,
      note: doc.note.isEmpty ? noteBit : '${doc.note} · $noteBit',
    );
    _invoices[i] = updated;
    _setStock(uid, stock);

    if (doc.invoiceType == InvoiceType.credit && priceDiff.abs() > 0.001) {
      _master = _master.copyWith(
        customers: [
          for (final c in _master.customers)
            if (c.id == doc.customerId)
              c.copyWith(balance: max(0, c.balance + priceDiff))
            else
              c,
        ],
      );
    }
    if (doc.invoiceType == InvoiceType.cash && priceDiff.abs() > 0.001) {
      _syncShiftSafe();
    }
    return updated;
  }

  @override
  Future<ApprovalRequest> requestApproval({
    required ApprovalType type,
    required String salesmanId,
    required String salesmanName,
    required String customerId,
    required String customerName,
    required String summary,
    required double amount,
  }) async {
    await _io(300);
    final req = ApprovalRequest(
      id: _uuid.v4(),
      type: type,
      status: ApprovalStatus.pending,
      salesmanId: salesmanId,
      salesmanName: salesmanName,
      customerId: customerId,
      customerName: customerName,
      summary: summary,
      createdAt: DateTime.now(),
      amount: amount,
    );
    _approvals.add(req);
    _push(
      audience: 'supervisor',
      title: 'طلب موافقة',
      titleEn: 'Approval request',
      body: summary,
      bodyEn: summary,
      approvalId: req.id,
    );
    return req;
  }

  @override
  Future<List<ApprovalRequest>> approvalInbox() async {
    await _io(250);
    final copy = [..._approvals]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return copy;
  }

  @override
  Future<ApprovalRequest> decideApproval({
    required String id,
    required bool approve,
    String? reason,
  }) async {
    await _io(320);
    final i = _approvals.indexWhere((a) => a.id == id);
    if (i < 0) throw const ApiException(message: 'Order not found');
    _approvals[i] = _approvals[i].copyWith(
      status: approve ? ApprovalStatus.approved : ApprovalStatus.rejected,
      reason: reason,
    );
    final decided = _approvals[i];
    _approvalWatchers[id]?.add(decided);
    if (approve && decided.type == ApprovalType.newCustomer) {
      final idC = 'c-${_uuid.v4().substring(0, 6)}';
      final seq = _master.customers.length + 1;
      final addr = [
        decided.payload['address'] ?? '',
        if ((decided.payload['landmark'] ?? '').isNotEmpty)
          decided.payload['landmark']!,
      ].where((s) => s.isNotEmpty).join(' · ');
      final neu = Customer(
        id: idC,
        name: decided.payload['name'] ?? decided.customerName,
        nameEn:
            decided.payload['nameEn'] ??
            decided.payload['name'] ??
            decided.customerName,
        address: addr,
        phone: decided.payload['phone'] ?? '',
        lat: double.tryParse(decided.payload['lat'] ?? '') ?? 30.06,
        lng: double.tryParse(decided.payload['lng'] ?? '') ?? 31.33,
        geofenceRadiusM: 120,
        balance: 0,
        creditLimit:
            double.tryParse(decided.payload['requestedCreditLimit'] ?? '') ??
            3000,
        aging: const [
          AgingBucket(label: '0-30', amount: 0),
          AgingBucket(label: '31-60', amount: 0),
          AgingBucket(label: '61-90', amount: 0),
          AgingBucket(label: '90+', amount: 0),
        ],
        lastVisit: null,
        lastOrderAmount: 0,
        priceListId: 'pl-b',
        promoIds: const [],
        sequence: seq,
        distanceKm: 0.5,
        trn: (decided.payload['trn'] ?? '').isEmpty
            ? '—'
            : decided.payload['trn']!,
        areaId: (decided.payload['areaId'] ?? '').isEmpty
            ? 'area-nasr'
            : decided.payload['areaId']!,
        areaName: (decided.payload['areaName'] ?? '').isEmpty
            ? 'مدينة نصر'
            : decided.payload['areaName']!,
        areaNameEn: (decided.payload['areaNameEn'] ?? '').isEmpty
            ? 'Nasr City'
            : decided.payload['areaNameEn']!,
        suggestedTasks: TaskChecklistItem.decodeList(
          decided.payload['suggestedTasks'] ?? '',
        ),
      );
      _master = _master.copyWith(
        customers: [..._master.customers, neu],
        journey: [
          ..._master.journey,
          JourneyStop(
            sequence: seq,
            customerId: idC,
            status: VisitStatus.planned,
          ),
        ],
      );
    }
    _push(
      audience: 'salesman',
      title: approve ? 'تمت الموافقة' : 'تم الرفض',
      titleEn: approve ? 'Approved' : 'Rejected',
      body: decided.summary,
      bodyEn: decided.summary,
      approvalId: decided.id,
    );
    return decided;
  }

  @override
  Stream<ApprovalRequest> watchApproval(String id) {
    _approvalWatchers.putIfAbsent(
      id,
      () => StreamController<ApprovalRequest>.broadcast(),
    );
    return _approvalWatchers[id]!.stream;
  }

  @override
  Stream<List<RepPosition>> watchTeamPositions() async* {
    yield _team;
    yield* _teamCtrl.stream;
  }

  @override
  Future<List<RepPosition>> teamPositions() async {
    await _io(200);
    return _team;
  }

  @override
  Future<KpiSnapshot> teamKpis() async {
    await _io(280);
    final reps = _repDayStats();
    final visitsDone = reps.fold<int>(0, (a, r) => a + r.visitsDone);
    final visitsTotal = reps.fold<int>(0, (a, r) => a + r.visitsTotal);
    return KpiSnapshot(
      visitsDone: visitsDone,
      visitsTotal: visitsTotal,
      invoiceCount: reps.fold<int>(0, (a, r) => a + r.invoiceCount),
      invoiceTotal: reps.fold<double>(0, (a, r) => a + r.invoiceTotal),
      collectionTotal: reps.fold<double>(0, (a, r) => a + r.collectionTotal),
      pendingApprovals: _approvals
          .where((a) => a.status == ApprovalStatus.pending)
          .length,
      coveragePct: visitsTotal == 0 ? 0 : visitsDone / visitsTotal * 100,
      reps: reps,
    );
  }

  List<RepDayStats> _repDayStats() {
    final customers = _master.customers;
    final products = _master.products;
    String cust(int i) => customers[i % customers.length].name;

    RepDayStats liveSales() {
      final pos = _team.firstWhere(
        (t) => t.userId == 'u-sales',
        orElse: () => _team.first,
      );
      final done = _master.journey
          .where((s) => s.status == VisitStatus.completed)
          .toList();
      final pending = _master.journey
          .where((s) => s.status != VisitStatus.completed)
          .toList();
      final inv = _invoices
          .where(
            (i) =>
                !i.cancelled &&
                (i.salesmanId.isEmpty || i.salesmanId == 'u-sales'),
          )
          .toList();
      final sold = <String, SoldLine>{};
      for (final d in inv) {
        for (final l in d.lines) {
          final p = _master.product(l.productId);
          final prev = sold[p.id];
          sold[p.id] = SoldLine(
            productName: p.name,
            productNameEn: p.nameEn,
            qty: (prev?.qty ?? 0) + l.qtyBase,
            amount: (prev?.amount ?? 0) + l.lineTotal,
          );
        }
      }
      final journey = _journeys['u-sales'] ?? const <JourneyStop>[];
      final meta = _supervisorJourneyMeta['u-sales'];
      return RepDayStats(
        userId: 'u-sales',
        name: pos.name,
        nameEn: pos.nameEn,
        status: pos.status,
        visitsDone: done.length,
        visitsTotal: journey.isEmpty ? done.length : journey.length,
        invoiceCount: inv.length,
        invoiceTotal: inv.fold(0.0, (a, i) => a + i.total),
        collectionTotal: _collectionsFor('u-sales'),
        completedVisits: [
          for (final s in done) _master.customer(s.customerId).name,
        ],
        pendingVisits: [
          for (final s in pending) _master.customer(s.customerId).name,
        ],
        sold: sold.values.toList(),
        currentCustomer: pos.customerName,
        safeBalance: _safeFor('u-sales'),
        inventory: _inventoryStats('u-sales'),
        journeyStopCount: journey.length,
        hasSupervisorItinerary: meta != null,
        itineraryBy: meta?.by ?? '',
      );
    }

    SoldLine item(int pi, double qty, double amount) {
      final p = products[pi % products.length];
      return SoldLine(
        productName: p.name,
        productNameEn: p.nameEn,
        qty: qty,
        amount: amount,
      );
    }

    final extras = <RepDayStats>[
      for (final r in _team)
        if (r.userId != 'u-sales')
          RepDayStats(
            userId: r.userId,
            name: r.name,
            nameEn: r.nameEn,
            status: r.status,
            visitsDone: r.userId == 'u-r2'
                ? 5
                : r.userId == 'u-r3'
                ? 2
                : 4,
            visitsTotal: r.userId == 'u-r2'
                ? 8
                : r.userId == 'u-r3'
                ? 7
                : 9,
            invoiceCount: r.userId == 'u-r2'
                ? 4
                : r.userId == 'u-r3'
                ? 1
                : 3,
            invoiceTotal: r.userId == 'u-r2'
                ? 18640
                : r.userId == 'u-r3'
                ? 4200
                : 12880,
            collectionTotal: _collectionsFor(r.userId),
            safeBalance: _safeFor(r.userId),
            inventory: _inventoryStats(r.userId),
            journeyStopCount: (_journeys[r.userId] ?? const []).length,
            hasSupervisorItinerary: _supervisorJourneyMeta.containsKey(
              r.userId,
            ),
            itineraryBy: _supervisorJourneyMeta[r.userId]?.by ?? '',
            completedVisits: [
              if (r.userId == 'u-r2') ...[
                cust(0),
                cust(1),
                cust(2),
                cust(3),
                cust(4),
              ],
              if (r.userId == 'u-r3') ...[cust(5), cust(1)],
              if (r.userId == 'u-r4') ...[
                cust(2),
                cust(4),
                cust(0),
                cust(6 % customers.length),
              ],
            ],
            pendingVisits: [
              if (r.userId == 'u-r2') ...[
                cust(5),
                cust(6 % customers.length),
                cust(3),
              ],
              if (r.userId == 'u-r3') ...[
                cust(0),
                cust(2),
                cust(3),
                cust(4),
                cust(6 % customers.length),
              ],
              if (r.userId == 'u-r4') ...[
                cust(1),
                cust(3),
                cust(5),
                cust(6 % customers.length),
                cust(0),
              ],
            ],
            sold: [
              if (r.userId == 'u-r2') ...[
                item(0, 24, 228),
                item(2, 40, 280),
                item(6, 12, 1860),
              ],
              if (r.userId == 'u-r3') ...[item(1, 10, 180)],
              if (r.userId == 'u-r4') ...[item(3, 18, 540), item(4, 8, 720)],
            ],
            currentCustomer: r.customerName,
          ),
    ];
    return [liveSales(), ...extras];
  }

  @override
  Future<Shift> settleShift({
    required String shiftId,
    required double cashDeclared,
    required List<StockCountLine> counts,
    required List<String> handedChequeIds,
  }) async {
    await _io(800);
    for (var i = 0; i < _cheques.length; i++) {
      if (handedChequeIds.contains(_cheques[i].id)) {
        _cheques[i] = _cheques[i].copyWith(handedToCashierAt: DateTime.now());
      }
    }
    final mismatch = counts.any(
      (c) => c.variance.abs() > 0.001 && c.reason.trim().isEmpty,
    );
    if (mismatch) {
      throw const ApiException(
        message: 'Variance reason required for each mismatched SKU',
      );
    }
    _shift = _mustShift().copyWith(
      cashDeclared: cashDeclared,
      settled: true,
      cashierConfirmed: false,
      endedAt: DateTime.now(),
    );
    _push(
      audience: 'supervisor',
      title: 'تسوية بانتظار الصندوق',
      titleEn: 'Settlement awaiting cashier',
      body: 'المندوب أرسل تسوية اليوم',
      bodyEn: "Salesman submitted today's settlement",
    );
    return _shift!;
  }

  @override
  Future<BankTransferDeclaration> matchTransfer({
    required String id,
    required bool matched,
    required String matchedBy,
  }) async {
    await _io(280);
    final i = _transfers.indexWhere((t) => t.id == id);
    if (i < 0) throw const ApiException(message: 'Transfer not found');
    _transfers[i] = _transfers[i].copyWith(
      matchStatus: matched ? MatchStatus.matched : MatchStatus.unmatched,
      matchedAt: DateTime.now(),
      matchedBy: matchedBy,
    );
    return _transfers[i];
  }

  @override
  Future<FieldDocument> bumpPrintCount(String documentUuid) async {
    await _io(120);
    final i = _invoices.indexWhere((d) => d.uuid == documentUuid);
    if (i < 0) throw const ApiException(message: 'Document not found');
    _invoices[i] = _invoices[i].copyWith(
      printCount: _invoices[i].printCount + 1,
    );
    return _invoices[i];
  }

  @override
  Future<ApprovalRequest> registerCustomer({
    required String salesmanId,
    required String salesmanName,
    required String name,
    required String phone,
    required String address,
    required double lat,
    required double lng,
    required String channel,
    String nameEn = '',
    String contactName = '',
    String altPhone = '',
    String areaId = '',
    String areaName = '',
    String areaNameEn = '',
    String trn = '',
    String landmark = '',
    String notes = '',
    double? requestedCreditLimit,
    List<TaskChecklistItem> suggestedTasks = const [],
  }) async {
    await _io(400);
    final areaBit = areaName.isEmpty ? '' : ' · $areaName';
    final taskBit = suggestedTasks.isEmpty
        ? ''
        : ' · ${suggestedTasks.length} مهام';
    final req = ApprovalRequest(
      id: _uuid.v4(),
      type: ApprovalType.newCustomer,
      status: ApprovalStatus.pending,
      salesmanId: salesmanId,
      salesmanName: salesmanName,
      customerId: 'pending',
      customerName: name,
      summary: 'عميل جديد: $name · $channel$areaBit$taskBit',
      createdAt: DateTime.now(),
      payload: {
        'name': name,
        'nameEn': nameEn.isEmpty ? name : nameEn,
        'phone': phone,
        'altPhone': altPhone,
        'contactName': contactName,
        'address': address,
        'landmark': landmark,
        'lat': '$lat',
        'lng': '$lng',
        'channel': channel,
        'areaId': areaId,
        'areaName': areaName,
        'areaNameEn': areaNameEn,
        'trn': trn,
        'notes': notes,
        if (requestedCreditLimit != null)
          'requestedCreditLimit': '$requestedCreditLimit',
        if (suggestedTasks.isNotEmpty)
          'suggestedTasks': TaskChecklistItem.encodeList(suggestedTasks),
      },
    );
    _approvals.add(req);
    _push(
      audience: 'supervisor',
      title: 'عميل جديد',
      titleEn: 'New customer',
      body: req.summary,
      bodyEn: req.summary,
      approvalId: req.id,
    );
    return req;
  }

  @override
  Future<Shift> confirmCashier(String shiftId) async {
    await _io(350);
    _shift = _mustShift().copyWith(cashierConfirmed: true);
    _push(
      audience: 'salesman',
      title: 'الصندوق رحّل الإيصال',
      titleEn: 'Cashier posted receipt',
      body: 'تم تأكيد التسوية',
      bodyEn: 'Settlement confirmed',
    );
    return _shift!;
  }

  @override
  Future<Cart> quoteCart(Cart cart, String customerId) async {
    if (cart.customerId == null && customerId.isEmpty) return cart;
    final c = _master.customer(customerId);
    var lines = [...cart.lines];
    var promoHit = false;
    if (c.promoIds.contains('pr2')) {
      lines = [
        for (final l in lines)
          if (l.productId == 'p7' && l.qtyBase >= 24 && l.discountPct <= 8)
            l.copyWith(discountPct: 8, promoApplied: true)
          else
            l,
      ];
      promoHit = lines.any((l) => l.promoApplied);
    }
    return cart.copyWith(
      lines: lines,
      promoLabel: promoHit ? 'خصم 8٪ على الزيت — كرتونتين' : null,
      clearPromo: !promoHit,
    );
  }

  @override
  Future<List<CartLine>> lastOrderLines(String customerId) async {
    await _io(120);
    final prev = _invoices
        .where((d) => d.customerId == customerId && !d.cancelled)
        .toList();
    if (prev.isNotEmpty) return prev.last.lines;
    return const [
      CartLine(
        productId: 'p1',
        uomCode: 'PC',
        qty: 6,
        unitPrice: 9.5,
        discountPct: 0,
        vatRate: 0.14,
        factorToBase: 1,
      ),
      CartLine(
        productId: 'p3',
        uomCode: 'PC',
        qty: 10,
        unitPrice: 7,
        discountPct: 0,
        vatRate: 0.14,
        factorToBase: 1,
      ),
    ];
  }

  @override
  Future<List<DemoPrinter>> printers() async {
    await _io(120);
    return _printers;
  }

  @override
  Future<void> connectPrinter(String id) async {
    await _io(280);
    _printers = [
      for (final p in _printers)
        DemoPrinter(id: p.id, name: p.name, connected: p.id == id),
    ];
  }

  @override
  Future<void> bluetoothPrint(String documentUuid) async {
    await _io(500);
    if (!_printers.any((p) => p.connected)) {
      throw const ApiException(message: 'No Bluetooth printer connected');
    }
    await bumpPrintCount(documentUuid);
  }

  @override
  Future<List<AppNotification>> notificationsFor(String audience) async {
    await _io(120);
    return _notificationsOf(audience);
  }

  List<AppNotification> _notificationsOf(String audience) {
    return [
      for (final item in _notifs)
        if (item.audience == audience) item,
    ];
  }

  @override
  Stream<List<AppNotification>> watchNotifications(String audience) async* {
    yield _notificationsOf(audience);
    yield* _notifCtrl.stream.map((_) => _notificationsOf(audience));
  }

  @override
  Future<void> markNotificationsRead(String audience) async {
    await _io(60);
    for (var i = 0; i < _notifs.length; i++) {
      if (_notifs[i].audience == audience)
        _notifs[i] = _notifs[i].copyWith(read: true);
    }
    if (!_notifCtrl.isClosed) _notifCtrl.add(List.unmodifiable(_notifs));
  }

  @override
  Future<void> forceLogoutUser(String userId) async {
    await _io(120);
    _forcedOut.add(_mockUserId(userId));
    _push(
      audience: 'salesman',
      title: 'تم إنهاء جلستك',
      titleEn: 'Your session ended',
      body: 'طلب المشرف تسجيل الخروج عن بُعد',
      bodyEn: 'Supervisor requested remote logout',
    );
  }

  void _emitAssigned() {
    if (!_assignedCtrl.isClosed)
      _assignedCtrl.add(List.unmodifiable(_assignedTasks));
  }

  @override
  Future<List<Customer>> listCustomers() async {
    await _io(120);
    return List.unmodifiable(_master.customers);
  }

  @override
  Future<AssignedTask> assignTask({
    required String userId,
    required String title,
    VisitTaskKind kind = VisitTaskKind.check,
    String createdByName = '',
    String? areaId,
    String? areaName,
    String? customerId,
    String? customerName,
    double? lat,
    double? lng,
    List<TaskChecklistItem> checklist = const [],
    TaskPriority priority = TaskPriority.medium,
    DateTime? dueAt,
    bool addToJourney = true,
    bool fromItinerary = false,
  }) async {
    await _io(280);
    final targetUserId = _mockUserId(userId);
    final trimmed = title.trim();
    if (trimmed.isEmpty)
      throw const ApiException(message: 'Task title is required');
    // Standalone tasks need checklist; itinerary visit tasks may be route-only.
    if (checklist.isEmpty && !fromItinerary) {
      throw const ApiException(message: 'Add at least one checklist item');
    }
    final task = AssignedTask(
      id: _uuid.v4(),
      userId: targetUserId,
      title: trimmed,
      kind: kind,
      createdAt: DateTime.now(),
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
    _assignedTasks.insert(0, task);

    // Add / promote customer on salesman itinerary.
    if (addToJourney && customerId != null && customerId.isNotEmpty) {
      final current = List<JourneyStop>.from(
        _journeys[targetUserId] ?? const <JourneyStop>[],
      );
      final existing = current
          .where((s) => s.customerId == customerId)
          .toList();
      final rest = current.where((s) => s.customerId != customerId).toList();
      final head = existing.isNotEmpty
          ? existing.first
          : JourneyStop(
              sequence: 0,
              customerId: customerId,
              status: VisitStatus.planned,
            );
      final renumbered = [
        JourneyStop(
          sequence: 1,
          customerId: head.customerId,
          status: head.status,
        ),
        for (var i = 0; i < rest.length; i++)
          JourneyStop(
            sequence: i + 2,
            customerId: rest[i].customerId,
            status: rest[i].status,
          ),
      ];
      _journeys[targetUserId] = renumbered;
      if (targetUserId == salesman.id) {
        _master = _master.copyWith(
          journey: renumbered,
          syncedAt: DateTime.now(),
        );
      }
      _emitJourneys();
    }

    // Attach same checklist to open visit for that customer (match supervisor items).
    if (targetUserId == salesman.id &&
        customerId != null &&
        customerId.isNotEmpty) {
      final open = _visits.cast<Visit?>().firstWhere(
        (v) => v != null && v.isOpen && v.customerId == customerId,
        orElse: () => null,
      );
      if (open != null) {
        final i = _visits.indexWhere((v) => v.uuid == open.uuid);
        if (i >= 0) {
          _visits[i] = open.copyWith(tasks: _visitTasksForCustomer(customerId));
        }
      }
    }

    final hasReplacement = checklist.any(
      (c) => c.id == 'replacement_items' || c.title.contains('استبدال'),
    );
    final hasReturn = checklist.any(
      (c) => c.id == 'return_items' || c.title.contains('مرتجع'),
    );
    // Replacement / return → appear as emp tasks only (no notification).
    if (!hasReplacement && !hasReturn) {
      final dueLabel = dueAt == null
          ? ''
          : ' · ${dueAt.day}/${dueAt.month} ${dueAt.hour.toString().padLeft(2, '0')}:${dueAt.minute.toString().padLeft(2, '0')}';
      final custLabel = (customerName == null || customerName.isEmpty)
          ? ''
          : ' · $customerName';
      final prioLabel = switch (priority) {
        TaskPriority.high => ' · عالية',
        TaskPriority.medium => ' · متوسطة',
        TaskPriority.low => ' · منخفضة',
      };
      final prioLabelEn = switch (priority) {
        TaskPriority.high => ' · High',
        TaskPriority.medium => ' · Medium',
        TaskPriority.low => ' · Low',
      };
      _push(
        audience: 'salesman',
        title: 'مهمة جديدة',
        titleEn: 'New task',
        body: '$trimmed$custLabel$prioLabel$dueLabel',
        bodyEn: '$trimmed$custLabel$prioLabelEn$dueLabel',
      );
    }
    _emitAssigned();
    return task;
  }

  @override
  Future<List<AssignedTask>> assignedTasks(String userId) async {
    await _io(120);
    final targetUserId = _mockUserId(userId);
    return _assignedTasks.where((t) => t.userId == targetUserId).toList();
  }

  @override
  Future<AssignedTask> completeAssignedTask(String id) async {
    await _io(180);
    final i = _assignedTasks.indexWhere((t) => t.id == id);
    if (i < 0) throw const ApiException(message: 'Task not found');
    final updated = _assignedTasks[i].copyWith(done: true);
    _assignedTasks[i] = updated;
    for (var v = 0; v < _visits.length; v++) {
      final tasks = [
        for (final t in _visits[v].tasks)
          (t.id == id || t.id.startsWith('${id}__'))
              ? t.copyWith(done: true)
              : t,
      ];
      _visits[v] = _visits[v].copyWith(tasks: tasks);
    }
    _emitAssigned();
    return updated;
  }

  @override
  Future<Visit?> getVisit(String visitUuid) async {
    await _io(60);
    final i = _visits.indexWhere((v) => v.uuid == visitUuid);
    if (i < 0) return null;
    return _visits[i];
  }

  @override
  Stream<List<AssignedTask>> watchAssignedTasks(String userId) async* {
    final targetUserId = _mockUserId(userId);
    List<AssignedTask> tasksOfUser(List<AssignedTask> tasks) {
      return [
        for (final task in tasks)
          if (task.userId == targetUserId) task,
      ];
    }

    yield tasksOfUser(_assignedTasks);
    yield* _assignedCtrl.stream.map(tasksOfUser);
  }

  @override
  Future<List<JourneyStop>> journeyForUser(String userId) async {
    await _io(120);
    return List.unmodifiable(_journeys[_mockUserId(userId)] ?? const []);
  }

  @override
  Future<List<JourneyStop>> setJourneyForUser({
    required String userId,
    required List<String> customerIds,
    List<List<TaskChecklistItem>> checklists = const [],
    String createdByName = '',
  }) async {
    await _io(320);
    final targetUserId = _mockUserId(userId);
    if (customerIds.isEmpty) {
      throw const ApiException(
        message: 'Add at least one customer to the route',
      );
    }
    final prev = _journeys[targetUserId] ?? const <JourneyStop>[];
    final prevById = {for (final s in prev) s.customerId: s};
    final stops = <JourneyStop>[
      for (var i = 0; i < customerIds.length; i++)
        JourneyStop(
          sequence: i + 1,
          customerId: customerIds[i],
          status: prevById[customerIds[i]]?.status ?? VisitStatus.planned,
          checklist: i < checklists.length
              ? List.unmodifiable(checklists[i])
              : const [],
        ),
    ];
    _journeys[targetUserId] = stops;
    _supervisorJourneyMeta[targetUserId] = (
      by: createdByName,
      at: DateTime.now(),
    );
    // Drop previous open itinerary-sourced tasks — rebuild happens from UI.
    final before = _assignedTasks.length;
    _assignedTasks.removeWhere(
      (t) => t.userId == targetUserId && t.fromItinerary && !t.done,
    );
    if (_assignedTasks.length != before) _emitAssigned();
    if (targetUserId == salesman.id) {
      _master = _master.copyWith(journey: stops, syncedAt: DateTime.now());
    }
    final names = [
      for (final id in customerIds.take(3))
        _master.customers.where((c) => c.id == id).firstOrNull?.name ?? id,
    ].join('، ');
    final more = customerIds.length > 3 ? ' +${customerIds.length - 3}' : '';
    _push(
      audience: 'salesman',
      title: 'مسار رحلة جديد',
      titleEn: 'New itinerary',
      body: '${stops.length} توقفات: $names$more',
      bodyEn: '${stops.length} stops: $names$more',
    );
    _emitJourneys();
    return List.unmodifiable(stops);
  }

  @override
  Stream<List<JourneyStop>> watchJourney(String userId) async* {
    final targetUserId = _mockUserId(userId);
    yield List.unmodifiable(_journeys[targetUserId] ?? const []);
    yield* _journeyCtrl.stream.map(
      (m) => List.unmodifiable(m[targetUserId] ?? const []),
    );
  }
}
