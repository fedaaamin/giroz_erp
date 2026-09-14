import 'package:giroz_erp/features/hr/data/datasources/hr_remote_datasource.dart';
import 'package:giroz_erp/features/hr_requests/data/mappers/employee_request_mapper.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/request_type_info.dart';
import 'package:giroz_erp/features/hr_requests/domain/repositories/hr_requests_repository.dart';

class HrRequestsRepositoryImpl implements HrRequestsRepository {
  HrRequestsRepositoryImpl(this._remote);

  final HrRemoteDataSource _remote;

  @override
  Future<PagedEmployeeRequests> getRequests({
    int pageNumber = 1,
    int pageSize = 100,
    int? requestType,
    int? status,
    DateTime? fromDate,
  }) async {
    final page = await _remote.getRequests(
      pageNumber: pageNumber,
      pageSize: pageSize,
      requestType: requestType,
      status: status,
      fromDate: fromDate,
    );
    return EmployeeRequestMapper.fromPaged(page);
  }

  @override
  Future<EmployeeRequest> getRequestById(int id) async {
    final model = await _remote.getRequestById(id);
    return EmployeeRequestMapper.fromModel(model);
  }

  @override
  Future<List<RequestTypeInfo>> getRequestTypes() async {
    final types = await _remote.getRequestTypes();
    return types.map(EmployeeRequestMapper.fromTypeModel).toList();
  }

  @override
  Future<EmployeeRequest> createRequest({
    required int requestType,
    required Map<String, dynamic> fields,
  }) async {
    final model = await _remote.createRequest(
      requestType: requestType,
      fields: fields,
    );
    return EmployeeRequestMapper.fromModel(model);
  }

  @override
  Future<EmployeeRequest> updateRequest({
    required int id,
    required Map<String, dynamic> fields,
  }) async {
    final model = await _remote.updateRequest(id: id, fields: fields);
    return EmployeeRequestMapper.fromModel(model);
  }

  @override
  Future<void> cancelRequest(int id) => _remote.cancelRequest(id);
}
