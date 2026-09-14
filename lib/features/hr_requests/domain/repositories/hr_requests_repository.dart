import 'package:giroz_erp/features/hr_requests/domain/entities/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/request_type_info.dart';

abstract class HrRequestsRepository {
  Future<PagedEmployeeRequests> getRequests({
    int pageNumber = 1,
    int pageSize = 100,
    int? requestType,
    int? status,
    DateTime? fromDate,
  });

  Future<EmployeeRequest> getRequestById(int id);

  Future<List<RequestTypeInfo>> getRequestTypes();

  Future<EmployeeRequest> createRequest({
    required int requestType,
    required Map<String, dynamic> fields,
  });

  Future<EmployeeRequest> updateRequest({
    required int id,
    required Map<String, dynamic> fields,
  });

  Future<void> cancelRequest(int id);
}
