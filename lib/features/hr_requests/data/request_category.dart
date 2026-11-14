import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/models/request_type_info.dart';

enum HrRequestCategory { leave, general }

/// Fallback leave type ids when `/types` omits leave flags/names.
const Set<int> _knownLeaveTypeIds = {1, 2, 3, 4, 9};

Set<int> leaveTypeIdsFrom(List<RequestTypeInfo> types) {
  final fromFlags = <int>{
    for (final type in types)
      if (type.requiresDateRange || _looksLikeLeaveName(type.name)) type.id,
  };
  if (fromFlags.isEmpty) return _knownLeaveTypeIds;
  return fromFlags;
}

bool isLeaveRequest(EmployeeRequest request, Set<int> leaveTypeIds) {
  final typeId = request.requestType;
  if (typeId != null && leaveTypeIds.contains(typeId)) return true;
  if (_looksLikeLeaveName(request.requestTypeName)) return true;
  return false;
}

bool matchesCategory({
  required EmployeeRequest request,
  required HrRequestCategory category,
  required Set<int> leaveTypeIds,
}) {
  final leave = isLeaveRequest(request, leaveTypeIds);
  return switch (category) {
    HrRequestCategory.leave => leave,
    HrRequestCategory.general => !leave,
  };
}

List<EmployeeRequest> filterByCategory({
  required List<EmployeeRequest> items,
  required HrRequestCategory category,
  required Set<int> leaveTypeIds,
}) {
  return items
      .where(
        (item) => matchesCategory(
          request: item,
          category: category,
          leaveTypeIds: leaveTypeIds,
        ),
      )
      .toList(growable: false);
}

List<RequestTypeInfo> typesForCategory({
  required List<RequestTypeInfo> types,
  required HrRequestCategory category,
  required Set<int> leaveTypeIds,
}) {
  return types
      .where((type) {
        final leave =
            leaveTypeIds.contains(type.id) || _looksLikeLeaveName(type.name);
        return switch (category) {
          HrRequestCategory.leave => leave,
          HrRequestCategory.general => !leave,
        };
      })
      .toList(growable: false);
}

bool _looksLikeLeaveName(String? raw) {
  final name = (raw ?? '').trim().toLowerCase();
  if (name.isEmpty) return false;
  return name.contains('leave') ||
      name.contains('vacation') ||
      name.contains('sick') ||
      name.contains('holiday') ||
      name.contains('annual');
}
