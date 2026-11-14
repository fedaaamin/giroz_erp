import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/api_response.dart';
import 'package:giroz_erp/features/hr/data/models/request_models.dart';
import 'package:giroz_erp/features/hr/data/models/request_type_models.dart';
import 'package:giroz_erp/features/hr_requests/data/mappers/employee_request_mapper.dart';
import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/models/request_reject_reason.dart';
import 'package:giroz_erp/features/hr_requests/data/models/request_type_info.dart';
import 'package:giroz_erp/features/hr_requests/data/models/requests_filter_lookups.dart';
import 'package:giroz_erp/features/hr_requests/data/models/team_pending_count.dart';

class HrRequestsRepository {
  HrRequestsRepository(this._client);

  final ApiClient _client;

  Future<PagedEmployeeRequests> getRequests({
    int pageNumber = 1,
    int pageSize = 100,
    int? requestType,
    int? status,
    DateTime? fromDate,
  }) async {
    final page = await _loadRequests(
      path: ApiConfig.requests,
      pageNumber: pageNumber,
      pageSize: pageSize,
      requestType: requestType,
      status: status,
      fromDate: fromDate,
    );
    return EmployeeRequestMapper.fromPaged(page);
  }

  Future<PagedEmployeeRequests> getTeamRequests({
    int pageNumber = 1,
    int pageSize = 100,
    int? requestType,
    int? status,
    String? employeeId,
    DateTime? fromDate,
  }) async {
    final page = await _loadRequests(
      path: ApiConfig.requestsTeam,
      pageNumber: pageNumber,
      pageSize: pageSize,
      requestType: requestType,
      status: status,
      employeeId: employeeId,
      fromDate: fromDate,
    );
    return EmployeeRequestMapper.fromPaged(page);
  }

  Future<RequestsFilterLookups> getFilterLookups() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.requestsFiltersLookup,
    );
    return _requireData(
      res.data,
      RequestsFilterLookups.fromJson,
      empty: const RequestsFilterLookups(),
    );
  }

  Future<TeamPendingCount> getTeamPendingCount() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.requestsTeamPendingCount,
    );
    return _requireData(
      res.data,
      TeamPendingCount.fromJson,
      empty: const TeamPendingCount(),
    );
  }

  Future<EmployeeRequest> getRequestById(int id) async {
    final model = await _loadRequestById(id);
    return EmployeeRequestMapper.fromModel(model);
  }

  Future<List<RequestTypeInfo>> getRequestTypes() async {
    final types = await _loadRequestTypes();
    return types.map(EmployeeRequestMapper.fromTypeModel).toList();
  }

  Future<EmployeeRequest> createRequest({
    required int requestType,
    required Map<String, dynamic> fields,
  }) async {
    final model = await _postRequest(
      requestType: requestType,
      fields: fields,
    );
    return EmployeeRequestMapper.fromModel(model);
  }

  Future<EmployeeRequest> updateRequest({
    required int id,
    required Map<String, dynamic> fields,
  }) async {
    final model = await _putRequest(id: id, fields: fields);
    return EmployeeRequestMapper.fromModel(model);
  }

  Future<void> cancelRequest(int id) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.requestCancel(id),
    );
    final body = res.data;
    if (body == null) return;
    final parsed = ApiResponse.fromJson(body, (_) => true);
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
  }

  Future<List<RequestRejectReason>> getRejectReasons() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.requestRejectReasons,
    );
    final body = res.data;
    if (body == null) return const [];
    final parsed = ApiResponse.fromJson(body, (raw) {
      if (raw is! List) return const <RequestRejectReason>[];
      return [
        for (final item in raw)
          if (item is Map)
            RequestRejectReason.fromJson(Map<String, dynamic>.from(item)),
      ];
    });
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data ?? const [];
  }

  Future<void> approveRequest(int id, {String notes = ''}) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.requestApprove(id),
      data: {'Notes': notes},
    );
    final body = res.data;
    if (body == null) return;
    final parsed = ApiResponse.fromJson(body, (_) => true);
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
  }

  Future<void> rejectRequest(
    int id, {
    required int rejectReasonId,
    String rejectReasonNotes = '',
  }) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.requestReject(id),
      data: {
        'RejectReasonId': rejectReasonId,
        'RejectReasonNotes': rejectReasonNotes,
      },
    );
    final body = res.data;
    if (body == null) return;
    final parsed = ApiResponse.fromJson(body, (_) => true);
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
  }

  Future<PagedRequestsModel> _loadRequests({
    required String path,
    int pageNumber = 1,
    int pageSize = 50,
    int? requestType,
    int? status,
    String? employeeId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final trimmedEmployeeId = employeeId?.trim();
    final query = <String, dynamic>{
      'PageNumber': pageNumber,
      'PageSize': pageSize,
    };
    if (requestType != null) query['RequestType'] = requestType;
    if (status != null) query['Status'] = status;
    if (trimmedEmployeeId != null && trimmedEmployeeId.isNotEmpty) {
      query['EmployeeId'] = trimmedEmployeeId;
    }
    if (fromDate != null) {
      query['FromDate'] = _dateQueryValue(fromDate);
    }
    if (toDate != null) {
      query['ToDate'] = _dateQueryValue(toDate);
    }

    final res = await _client.get<Map<String, dynamic>>(
      path,
      queryParameters: query,
    );
    return _requireData(
      res.data,
      PagedRequestsModel.fromJson,
      empty: const PagedRequestsModel(),
    );
  }

  static String _dateQueryValue(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<RequestResponseModel> _loadRequestById(int id) async {
    final res = await _client.get<Map<String, dynamic>>(
      '${ApiConfig.requests}/$id',
    );
    return _requireData(
      res.data,
      RequestResponseModel.fromJson,
      empty: const RequestResponseModel(),
    );
  }

  Future<List<RequestTypeInfoModel>> _loadRequestTypes() async {
    final res = await _client.get<dynamic>(
      ApiConfig.requestTypes,
      options: Options(responseType: ResponseType.json),
    );
    final types = parseRequestTypesResponse(res.data);
    if (types.isEmpty) {
      throw const ApiException(
        message: 'No request types returned from /api/requests/types',
      );
    }
    return types;
  }

  Future<RequestResponseModel> _postRequest({
    required int requestType,
    required Map<String, dynamic> fields,
  }) async {
    final form = _requestFormData(fields: fields, includeType: requestType);
    if (kDebugMode) {
      debugPrint(
        'CREATE /api/requests fields=${form.fields.map((e) => '${e.key}=${e.value}').toList()} files=${form.files.map((e) => e.key).toList()}',
      );
    }

    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.requests,
      data: form,
    );
    if (kDebugMode) {
      debugPrint('CREATE /api/requests response=${res.data}');
    }
    return _requireData(
      res.data,
      RequestResponseModel.fromJson,
      empty: const RequestResponseModel(),
    );
  }

  Future<RequestResponseModel> _putRequest({
    required int id,
    required Map<String, dynamic> fields,
  }) async {
    final form = _requestFormData(fields: fields, includeType: null);
    final res = await _client.put<Map<String, dynamic>>(
      ApiConfig.requestById(id),
      data: form,
    );
    return _requireData(
      res.data,
      RequestResponseModel.fromJson,
      empty: const RequestResponseModel(),
    );
  }

  FormData _requestFormData({
    required Map<String, dynamic> fields,
    int? includeType,
  }) {
    const aliases = <String, String>{
      'AttachmentUpload': 'Attachment',
      'LoanMonths': 'LoanRepaymentMonths',
    };

    final form = FormData();
    if (includeType != null) {
      form.fields.add(MapEntry('RequestType', '$includeType'));
    }

    var hasDetails = false;
    String? vacationStart;
    fields.forEach((key, value) {
      final formKey = aliases[key] ?? key;
      if (value is MultipartFile) {
        form.files.add(MapEntry(formKey, value));
        return;
      }
      if (value == null) return;
      final text = value.toString().trim();
      if (text.isEmpty) return;
      if (formKey == 'RequestDetails') hasDetails = true;
      if (formKey == 'VacationStartDate') vacationStart = text;
      form.fields.add(MapEntry(formKey, text));
    });
    if (!hasDetails) {
      throw const ApiException(
        message: 'Request Details required',
        statusCode: 400,
      );
    }
    if (vacationStart != null && !form.fields.any((e) => e.key == 'DateFrom')) {
      form.fields.add(MapEntry('DateFrom', vacationStart!));
    }
    return form;
  }

  T _requireData<T>(
    Map<String, dynamic>? body,
    T Function(Map<String, dynamic> json) parse, {
    required T empty,
  }) {
    if (body == null) return empty;

    final envelope = ApiEnvelope.unwrapNestedResult(body);
    final parsed = ApiResponse.fromJson(envelope, (raw) {
      if (raw == null) return null;
      if (raw is! Map) return null;
      return parse(Map<String, dynamic>.from(raw));
    });
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data ?? empty;
  }

}
