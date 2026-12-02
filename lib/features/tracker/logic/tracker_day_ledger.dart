import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';

/// An open credit invoice and how much is still collectable on it.
class OpenInvoice extends Equatable {
  const OpenInvoice({required this.invoice, required this.remaining});

  final FieldDocument invoice;
  final double remaining;

  @override
  List<Object?> get props => [invoice.uuid, remaining];
}

/// Documents the salesman posted today (invoices, collections, cheques).
///
/// The backend returns each posted document once, so the session keeps them
/// here to power the safe, settlement, collection and replacement screens.
class TrackerDayLedger extends Equatable {
  const TrackerDayLedger({
    this.invoices = const [],
    this.collections = const [],
    this.cheques = const [],
  });

  final List<FieldDocument> invoices;
  final List<CollectionEntry> collections;
  final List<ChequeReceipt> cheques;

  static const double _settledTolerance = 0.001;

  TrackerDayLedger withInvoice(FieldDocument document) {
    return TrackerDayLedger(
      invoices: [...invoices, document],
      collections: collections,
      cheques: cheques,
    );
  }

  /// Swaps a posted invoice for its updated version (cancel / replacement).
  TrackerDayLedger withUpdatedInvoice(FieldDocument updated) {
    return TrackerDayLedger(
      invoices: [
        for (final invoice in invoices)
          invoice.uuid == updated.uuid ? updated : invoice,
      ],
      collections: collections,
      cheques: cheques,
    );
  }

  TrackerDayLedger withCollection(
    CollectionEntry entry,
    ChequeReceipt? cheque,
  ) {
    return TrackerDayLedger(
      invoices: invoices,
      collections: [...collections, entry],
      cheques: cheque == null ? cheques : [...cheques, cheque],
    );
  }

  TrackerDayLedger withChequesHanded(List<String> chequeIds) {
    final handedAt = DateTime.now();
    return TrackerDayLedger(
      invoices: invoices,
      collections: collections,
      cheques: [
        for (final cheque in cheques)
          chequeIds.contains(cheque.id)
              ? cheque.copyWith(handedToCashierAt: handedAt)
              : cheque,
      ],
    );
  }

  List<FieldDocument> get activeInvoices {
    return [
      for (final invoice in invoices)
        if (!invoice.cancelled) invoice,
    ];
  }

  List<FieldDocument> get cashInvoices {
    return [
      for (final invoice in activeInvoices)
        if (invoice.invoiceType == InvoiceType.cash) invoice,
    ];
  }

  /// Cash collected on credit invoices (cash invoices are already in the safe).
  List<CollectionEntry> get cashCollections {
    return [
      for (final entry in collections)
        if (entry.method == PaymentMethod.cash && !_isOnCashInvoice(entry))
          entry,
    ];
  }

  bool _isOnCashInvoice(CollectionEntry entry) {
    final invoiceId = entry.invoiceId;
    if (invoiceId == null) return false;
    final invoice = invoices
        .where((item) => item.uuid == invoiceId)
        .firstOrNull;
    return invoice?.invoiceType == InvoiceType.cash;
  }

  /// Safe = cash invoices + cash collections on credit invoices.
  double get safeBalance {
    final fromInvoices = cashInvoices.fold(
      0.0,
      (sum, item) => sum + item.total,
    );
    final fromCollections = cashCollections.fold(
      0.0,
      (sum, item) => sum + item.amount,
    );
    return fromInvoices + fromCollections;
  }

  FieldDocument? invoiceByUuid(String uuid) {
    return invoices.where((invoice) => invoice.uuid == uuid).firstOrNull;
  }

  /// Credit total minus prior collections for [customerId] (optionally one invoice).
  double collectableFor(String customerId, {String? invoiceId}) {
    final creditInvoices = _creditInvoicesOf(customerId, invoiceId: invoiceId);
    if (creditInvoices.isEmpty) return 0;
    final invoiceIds = {for (final invoice in creditInvoices) invoice.uuid};
    var due = creditInvoices.fold(0.0, (sum, item) => sum + item.total);
    for (final entry in collections) {
      if (_countsAgainst(entry, customerId, invoiceIds, invoiceId)) {
        due -= entry.amount;
      }
    }
    return due < 0 ? 0 : due;
  }

  bool _countsAgainst(
    CollectionEntry entry,
    String customerId,
    Set<String> invoiceIds,
    String? invoiceId,
  ) {
    if (entry.customerId != customerId) return false;
    if (entry.invoiceId != null) return invoiceIds.contains(entry.invoiceId);
    return invoiceId == null;
  }

  List<FieldDocument> _creditInvoicesOf(
    String customerId, {
    String? invoiceId,
  }) {
    return [
      for (final invoice in activeInvoices)
        if (invoice.customerId == customerId &&
            invoice.invoiceType == InvoiceType.credit &&
            (invoiceId == null || invoice.uuid == invoiceId))
          invoice,
    ];
  }

  /// Open credit invoices for one customer, newest first.
  List<OpenInvoice> openInvoicesFor(String customerId) {
    return _openFrom(_creditInvoicesOf(customerId));
  }

  /// All open credit invoices today (end-of-day settlement), newest first.
  List<OpenInvoice> get openInvoices {
    final credit = [
      for (final invoice in activeInvoices)
        if (invoice.invoiceType == InvoiceType.credit) invoice,
    ];
    return _openFrom(credit);
  }

  List<OpenInvoice> _openFrom(List<FieldDocument> candidates) {
    final open = <OpenInvoice>[];
    for (final invoice in candidates) {
      final remaining = collectableFor(
        invoice.customerId,
        invoiceId: invoice.uuid,
      );
      if (remaining > _settledTolerance) {
        open.add(OpenInvoice(invoice: invoice, remaining: remaining));
      }
    }
    open.sort((a, b) => b.invoice.createdAt.compareTo(a.invoice.createdAt));
    return open;
  }

  @override
  List<Object?> get props => [invoices, collections, cheques];
}
