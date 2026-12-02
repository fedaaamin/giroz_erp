import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';

/// Invoices / collections / cheques for the salesman's current day.
class DayLedgerSnapshot {
  const DayLedgerSnapshot({
    this.invoices = const [],
    this.collections = const [],
    this.cheques = const [],
  });

  final List<FieldDocument> invoices;
  final List<CollectionEntry> collections;
  final List<ChequeReceipt> cheques;
}
