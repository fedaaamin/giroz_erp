import 'package:giroz_erp/features/hr_requests/domain/entities/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/request_type_info.dart';
import 'package:giroz_erp/features/hr_requests/domain/repositories/hr_requests_repository.dart';

class GetMyRequests {
  const GetMyRequests(this._repository);
  final HrRequestsRepository _repository;

  Future<PagedEmployeeRequests> call({
    int pageNumber = 1,
    int pageSize = 100,
    int? requestType,
    int? status,
    DateTime? fromDate,
  }) =>
      _repository.getRequests(
        pageNumber: pageNumber,
        pageSize: pageSize,
        requestType: requestType,
        status: status,
        fromDate: fromDate,
      );
}

class GetRequestById {
  const GetRequestById(this._repository);
  final HrRequestsRepository _repository;

  Future<EmployeeRequest> call(int id) => _repository.getRequestById(id);
}

class GetRequestTypes {
  const GetRequestTypes(this._repository);
  final HrRequestsRepository _repository;

  Future<List<RequestTypeInfo>> call() => _repository.getRequestTypes();
}

class CreateEmployeeRequest {
  const CreateEmployeeRequest(this._repository);
  final HrRequestsRepository _repository;

  Future<EmployeeRequest> call({
    required int requestType,
    required Map<String, dynamic> fields,
  }) =>
      _repository.createRequest(requestType: requestType, fields: fields);
}

class UpdateEmployeeRequest {
  const UpdateEmployeeRequest(this._repository);
  final HrRequestsRepository _repository;

  Future<EmployeeRequest> call({
    required int id,
    required Map<String, dynamic> fields,
  }) =>
      _repository.updateRequest(id: id, fields: fields);
}

class CancelEmployeeRequest {
  const CancelEmployeeRequest(this._repository);
  final HrRequestsRepository _repository;

  Future<void> call(int id) => _repository.cancelRequest(id);
}
