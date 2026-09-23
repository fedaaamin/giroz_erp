import 'package:giroz_erp/features/kpi/data/models/kpi_record.dart';

class KpiFilterResult {
  const KpiFilterResult({
    this.reset = false,
    this.query = '',
    this.status,
    this.newestFirst = true,
    this.fromDate,
    this.toDate,
  });

  final bool reset;
  final String query;
  final KpiStatus? status;
  final bool newestFirst;
  final DateTime? fromDate;
  final DateTime? toDate;
}
