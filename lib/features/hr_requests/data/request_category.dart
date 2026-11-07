import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/models/request_type_info.dart';

enum HrRequestCategory { leave, general }

/// Known leave type ids when `/types` omits `requiresDateRange`.
const Set<int> _knownLeaveTypeIds = {1, 2, 9};

Set<int> leaveTypeIdsFrom(List<RequestTypeInfo> types) {
  final fromFlags = <int>{
    for (final type in types)
      if (type.requiresDateRange) type.id,
  };
  if (fromFlags.isEmpty) return _knownLeaveTypeIds;
  return fromFlags;
}

bool isLeaveRequest(EmployeeRequest request, Set<int> leaveTypeIds) {
  final typeId = request.requestType;
  if (typeId == null) return false;
  return leaveTypeIds.contains(typeId);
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
        final leave = leaveTypeIds.contains(type.id);
        return switch (category) {
          HrRequestCategory.leave => leave,
          HrRequestCategory.general => !leave,
        };
      })
      .toList(growable: false);
}
