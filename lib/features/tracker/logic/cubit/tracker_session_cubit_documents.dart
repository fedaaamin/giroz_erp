part of 'tracker_session_cubit.dart';

// Invoices, collections, returns, replacements and new customers.

const String _noCustomerForCollectionMessage =
    'Pick a customer or invoice for collection';
const String _noCustomerForReturnMessage =
    "Pick a customer from today's plan before recording a return";
const String _noCustomerForInvoiceMessage = 'Pick a customer before posting';

mixin TrackerSessionDocuments
    on Cubit<TrackerSessionState>, TrackerSessionCore {
  Future<DocumentPostResult?> postInvoice(String idempotencyKey) async {
    final customerId = state.cart.customerId;
    if (customerId == null) {
      _reportError(_noCustomerForInvoiceMessage);
      return null;
    }
    final isDebitNote = state.cart.invoiceType == InvoiceType.debitNote;
    final result = await _run(
      () => _repository.postDocument(
        idempotencyKey: idempotencyKey,
        type: isDebitNote ? 'debit_note' : 'invoice',
        customerId: customerId,
        visitId: state.activeVisit?.uuid,
        cart: state.cart,
        salesmanId: _userId,
      ),
    );
    if (result == null) return null;
    final posted = result.document;
    if (posted != null) {
      emit(state.copyWith(ledger: state.ledger.withInvoice(posted)));
    }
    await syncToday();
    if (posted != null) await _replaceCart(Cart(customerId: customerId));
    return result;
  }

  Future<CollectionEntry?> collect({
    required PaymentMethod method,
    required double amount,
    String? invoiceId,
    String? customerId,
    ChequeReceipt? cheque,
    BankTransferDeclaration? transfer,
  }) async {
    final resolvedCustomerId =
        customerId ?? state.cart.customerId ?? state.activeVisit?.customerId;
    if (resolvedCustomerId == null || resolvedCustomerId.isEmpty) {
      _reportError(_noCustomerForCollectionMessage);
      return null;
    }
    final entry = await _run(
      () => _repository.postCollection(
        customerId: resolvedCustomerId,
        method: method,
        amount: amount,
        invoiceId: invoiceId,
        cheque: cheque,
        transfer: transfer,
      ),
    );
    if (entry == null) return null;
    emit(state.copyWith(ledger: state.ledger.withCollection(entry, cheque)));
    await syncToday();
    return entry;
  }

  Future<FieldDocument?> postReplacement({
    required String invoiceUuid,
    required List<ReplacementSwap> swaps,
  }) async {
    final document = await _run(
      () => _repository.postReplacement(invoiceUuid: invoiceUuid, swaps: swaps),
    );
    if (document == null) return null;
    emit(state.copyWith(ledger: state.ledger.withUpdatedInvoice(document)));
    await syncToday();
    return document;
  }

  Future<ReturnPostResult?> postReturn(
    String originalInvoiceId,
    List<ReturnLine> lines,
  ) async {
    final customerId =
        state.activeVisit?.customerId ??
        state.cart.customerId ??
        state.master?.journey.firstOrNull?.customerId;
    if (customerId == null) {
      _reportError(_noCustomerForReturnMessage);
      return null;
    }
    final result = await _run(
      () => _repository.postReturn(
        customerId: customerId,
        originalInvoiceId: originalInvoiceId,
        lines: lines,
        salesmanId: _userId,
        salesmanName: _userName,
      ),
    );
    if (result?.document != null) await syncToday();
    return result;
  }

  Future<FieldDocument?> cancelInvoice(String uuid, String reason) async {
    final document = await _run(
      () => _repository.cancelInvoice(invoiceUuid: uuid, reason: reason),
    );
    if (document == null) return null;
    emit(state.copyWith(ledger: state.ledger.withUpdatedInvoice(document)));
    await syncToday();
    return document;
  }

  Future<ApprovalRequest?> registerCustomer({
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
  }) {
    return _run(
      () => _repository.registerCustomer(
        salesmanId: _userId,
        salesmanName: _userName,
        name: name,
        phone: phone,
        address: address,
        lat: lat,
        lng: lng,
        channel: channel,
        nameEn: nameEn,
        contactName: contactName,
        altPhone: altPhone,
        areaId: areaId,
        areaName: areaName,
        areaNameEn: areaNameEn,
        trn: trn,
        landmark: landmark,
        notes: notes,
        requestedCreditLimit: requestedCreditLimit,
        suggestedTasks: suggestedTasks,
      ),
    );
  }
}
