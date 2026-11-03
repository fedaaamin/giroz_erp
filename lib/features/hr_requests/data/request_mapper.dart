import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/models/hr_request.dart';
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
    if (code == 2 || code == 3) return HrRequestStatus.approved;
    if (code == 4) return HrRequestStatus.rejected;
    return HrRequestStatus.pending;
  }

  static HrRequest toCard({
    required EmployeeRequest m,
    String? employeeName,
  }) {
    final status = statusOf(m);
    final type = (m.requestTypeName ?? 'Request').trim();
    final desc = (m.requestDetails ?? '').trim();
    final meta = _meta(m);
    final created = m.createdAt;
    final requestedOn = created == null
        ? null
        : 'Created ${DateFormat('MMM d, yyyy · HH:mm').format(created.toLocal())}';
    final name = (employeeName ?? m.employeeName)?.trim();
    final resolvedName = (name == null || name.isEmpty) ? '—' : name;
    final manager = (m.approvingManagerName ?? '').trim();
    final hr = (m.approvingHrName ?? '').trim();
    final rejection = (m.rejectionReason ?? '').trim();
    final hasAttachment =
        (m.attachmentUrl ?? '').trim().isNotEmpty ||
        (m.attachmentFileName ?? '').trim().isNotEmpty;

    return HrRequest(
      id: '${m.id ?? ''}',
      code: '#RQ-${m.id ?? '—'}',
      employeeName: resolvedName,
      department: manager.isEmpty ? '—' : 'Manager: $manager',
      type: type,
      status: status,
      statusName: (m.statusName ?? '').trim().isEmpty
          ? null
          : m.statusName!.trim(),
      description: desc.isEmpty ? type : desc,
      italicNote: desc.isNotEmpty,
      metaKind: meta.$1,
      metaLabel: meta.$2,
      requestedOn: requestedOn,
      initials: _initials(resolvedName),
      managerName: manager.isEmpty ? null : manager,
      hrName: hr.isEmpty ? null : hr,
      daysRequested: m.daysRequested,
      hasAttachment: hasAttachment,
      rejectionReason: rejection.isEmpty ? null : rejection,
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
      final label = days == null ? '$from – $to' : '$from – $to · $days days';
      return (HrRequestMetaKind.dateRange, label);
    }
    if (m.daysRequested != null) {
      return (HrRequestMetaKind.days, '${m.daysRequested} days requested');
    }
    if (m.minutes != null) {
      return (HrRequestMetaKind.time, '${m.minutes} minutes');
    }
    if ((m.requestedTime ?? '').trim().isNotEmpty) {
      return (HrRequestMetaKind.time, m.requestedTime!.trim());
    }
    return (HrRequestMetaKind.none, null);
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    return parts.take(2).map((e) => e[0].toUpperCase()).join();
  }
}
