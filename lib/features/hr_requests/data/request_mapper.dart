import 'package:giroz_erp/features/hr_requests/domain/entities/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/hr_request.dart';
import 'package:intl/intl.dart';

abstract final class RequestMapper {
  static HrRequestStatus statusOf(EmployeeRequest m) {
    final name = (m.statusName ?? '').toLowerCase();
    if (name.contains('pending')) return HrRequestStatus.pending;
    if (name.contains('approv')) return HrRequestStatus.approved;
    if (name.contains('reject') ||
        name.contains('denied') ||
        name.contains('cancel')) {
      return HrRequestStatus.rejected;
    }
    final code = m.status;
    if (code == 1 || code == 5) return HrRequestStatus.pending;
    if (code == 2) return HrRequestStatus.approved;
    if (code == 3 || code == 4) return HrRequestStatus.rejected;
    return HrRequestStatus.pending;
  }

  static HrRequest toCard({
    required EmployeeRequest m,
    required String employeeName,
  }) {
    final status = statusOf(m);
    final type = (m.requestTypeName ?? 'Request').trim();
    final desc = (m.requestDetails ?? '').trim();
    final meta = _meta(m);
    final created = m.createdAt;
    final requestedOn = created == null
        ? null
        : 'Requested on ${DateFormat('MMM d, yyyy').format(created)}';

    return HrRequest(
      id: '${m.id ?? ''}',
      code: '#RQ-${m.id ?? '—'}',
      employeeName: employeeName,
      department: '',
      type: type,
      status: status,
      description: desc.isEmpty ? type : desc,
      italicNote: true,
      metaKind: meta.$1,
      metaLabel: meta.$2,
      requestedOn: requestedOn,
      initials: _initials(employeeName),
    );
  }

  static (HrRequestMetaKind, String?) _meta(EmployeeRequest m) {
    if (m.loanAmount != null) {
      return (
        HrRequestMetaKind.amount,
        '\$${m.loanAmount!.toStringAsFixed(2)} requested',
      );
    }
    if (m.startDate != null || m.endDate != null) {
      final fmt = DateFormat('MMM d, yyyy');
      final from = m.startDate == null ? '—' : fmt.format(m.startDate!);
      final to = m.endDate == null ? '—' : fmt.format(m.endDate!);
      final days = m.daysRequested;
      final label = days == null ? '$from - $to' : '$from - $to ($days days)';
      return (HrRequestMetaKind.dateRange, label);
    }
    if (m.minutes != null) {
      return (HrRequestMetaKind.none, '${m.minutes} minutes');
    }
    if ((m.requestedTime ?? '').trim().isNotEmpty) {
      return (HrRequestMetaKind.none, m.requestedTime!.trim());
    }
    return (HrRequestMetaKind.none, null);
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    return parts.take(2).map((e) => e[0].toUpperCase()).join();
  }
}
