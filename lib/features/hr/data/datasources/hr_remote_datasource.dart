import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/network/api_client.dart';
import 'package:giroz_erp/core/network/api_exception.dart';
import 'package:giroz_erp/core/network/api_response.dart';
import 'package:giroz_erp/features/hr/data/models/attendance_models.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard_summary_model.dart';
import 'package:giroz_erp/features/hr/data/models/payslip_models.dart';
import 'package:giroz_erp/features/hr/data/models/request_models.dart';
import 'package:giroz_erp/features/hr/data/models/request_type_models.dart';
import 'package:giroz_erp/features/kpi/domain/entities/kpi_score_models.dart';

class HrRemoteDataSource {
  HrRemoteDataSource(this._client);

  final ApiClient _client;

  Future<DashboardSummaryModel> getProfileDashboard() async {
    final res =
        await _client.get<Map<String, dynamic>>(ApiConfig.profileDashboard);
    return _requireData(
      res.data,
      DashboardSummaryModel.fromJson,
      empty: const DashboardSummaryModel(),
    );
  }

  Future<AttendanceTodayModel?> getAttendanceToday() async {
    final res =
        await _client.get<Map<String, dynamic>>(ApiConfig.attendanceToday);
    final body = res.data;
    if (body == null) return null;
    final parsed = ApiResponse.fromJson(
      body,
      (raw) {
        if (raw == null) return null;
        return AttendanceTodayModel.fromJson(
          Map<String, dynamic>.from(raw as Map),
        );
      },
    );
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data;
  }

  Future<AttendanceSummaryModel> getAttendanceSummary({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.attendanceSummary,
      queryParameters: {
        if (startDate != null) 'startDate': startDate.toIso8601String(),
        if (endDate != null) 'endDate': endDate.toIso8601String(),
      },
    );
    return _requireData(
      res.data,
      AttendanceSummaryModel.fromJson,
      empty: const AttendanceSummaryModel(),
    );
  }

  Future<PagedAttendanceHistory> getAttendanceHistory({
    DateTime? startDate,
    DateTime? endDate,
    int pageNumber = 1,
    int pageSize = 100,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.attendanceHistory,
      queryParameters: {
        if (startDate != null) 'StartDate': startDate.toIso8601String(),
        if (endDate != null) 'EndDate': endDate.toIso8601String(),
        'PageNumber': pageNumber,
        'PageSize': pageSize,
      },
    );
    return _requireData(
      res.data,
      PagedAttendanceHistory.fromJson,
      empty: const PagedAttendanceHistory(),
    );
  }

  Future<GeofenceStatusModel> validateLocation({
    required double latitude,
    required double longitude,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.attendanceValidateLocation,
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
      },
    );
    return _requireData(
      res.data,
      GeofenceStatusModel.fromJson,
      empty: const GeofenceStatusModel(isWithinGeofence: false),
    );
  }

  Future<AttendanceTodayModel> checkIn({
    required double latitude,
    required double longitude,
    String? deviceId,
    String? notes,
  }) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.attendanceCheckIn,
      data: {
        'Latitude': latitude,
        'Longitude': longitude,
        'DeviceTimestamp': DateTime.now().toUtc().toIso8601String(),
        if (deviceId != null) 'DeviceId': deviceId,
        if (notes != null) 'Notes': notes,
      },
    );
    return _requireData(
      res.data,
      AttendanceTodayModel.fromJson,
      empty: const AttendanceTodayModel(),
    );
  }

  Future<AttendanceTodayModel> checkOut({
    required double latitude,
    required double longitude,
    String? deviceId,
    String? notes,
  }) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.attendanceCheckOut,
      data: {
        'Latitude': latitude,
        'Longitude': longitude,
        'DeviceTimestamp': DateTime.now().toUtc().toIso8601String(),
        if (deviceId != null) 'DeviceId': deviceId,
        if (notes != null) 'Notes': notes,
      },
    );
    return _requireData(
      res.data,
      AttendanceTodayModel.fromJson,
      empty: const AttendanceTodayModel(),
    );
  }

  Future<Map<String, dynamic>?> getProfile() async {
    final res = await _client.get<Map<String, dynamic>>(ApiConfig.profile);
    final body = res.data;
    if (body == null) return null;
    final parsed = ApiResponse.fromJson(
      body,
      (raw) => Map<String, dynamic>.from(raw as Map),
    );
    return parsed.data;
  }

  Future<PagedRequestsModel> getRequests({
    int pageNumber = 1,
    int pageSize = 50,
    int? requestType,
    int? status,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.requests,
      queryParameters: {
        'PageNumber': pageNumber,
        'PageSize': pageSize,
        if (requestType != null) 'RequestType': requestType,
        if (status != null) 'Status': status,
        if (fromDate != null) 'FromDate': fromDate.toIso8601String(),
        if (toDate != null) 'ToDate': toDate.toIso8601String(),
      },
    );
    return _requireData(
      res.data,
      PagedRequestsModel.fromJson,
      empty: const PagedRequestsModel(),
    );
  }

  Future<RequestResponseModel> getRequestById(int id) async {
    final res = await _client.get<Map<String, dynamic>>(
      '${ApiConfig.requests}/$id',
    );
    return _requireData(
      res.data,
      RequestResponseModel.fromJson,
      empty: const RequestResponseModel(),
    );
  }

  Future<List<RequestTypeInfoModel>> getRequestTypes() async {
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

  Future<List<KpiScoreListItemModel>> getKpiScores() async {
    final res = await _client.get<dynamic>(
      ApiConfig.kpiScores,
      options: Options(responseType: ResponseType.json),
    );
    return parseKpiScoresList(res.data);
  }

  Future<KpiScoreDetailModel> getKpiScoreById(String id) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.kpiScoreById(id),
    );
    return _requireData(
      res.data,
      KpiScoreDetailModel.fromJson,
      empty: const KpiScoreDetailModel(id: ''),
    );
  }

  Future<PagedPayslipsModel> getPayslips({
    int? year,
    int? month,
    int pageNumber = 1,
    int pageSize = 50,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.payslips,
      queryParameters: {
        if (year != null) 'Year': year,
        if (month != null) 'Month': month,
        'PageNumber': pageNumber,
        'PageSize': pageSize,
      },
    );
    return _requireData(
      res.data,
      PagedPayslipsModel.fromJson,
      empty: const PagedPayslipsModel(),
    );
  }

  Future<PayslipDetailModel> getPayslipById(int id) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.payslipById(id),
    );
    return _requireData(
      res.data,
      PayslipDetailModel.fromJson,
      empty: const PayslipDetailModel(id: 0),
    );
  }

  Future<YearlyPayslipSummaryModel> getPayslipsYearlySummary({
    int? year,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.payslipsYearlySummary,
      queryParameters: {
        if (year != null) 'year': year,
      },
    );
    return _requireData(
      res.data,
      YearlyPayslipSummaryModel.fromJson,
      empty: const YearlyPayslipSummaryModel(),
    );
  }

  Future<RequestResponseModel> createRequest({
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

  Future<RequestResponseModel> updateRequest({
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
    if (vacationStart != null &&
        !form.fields.any((e) => e.key == 'DateFrom')) {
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

    // Support both flat envelope and Task-like `{ Result: { Success, ... } }`.
    final envelope = () {
      final result = body['Result'] ?? body['result'];
      if (result is Map &&
          body['Success'] == null &&
          body['success'] == null) {
        return Map<String, dynamic>.from(result);
      }
      return body;
    }();

    final parsed = ApiResponse.fromJson(
      envelope,
      (raw) {
        if (raw == null) return null;
        if (raw is! Map) return null;
        return parse(Map<String, dynamic>.from(raw));
      },
    );
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data ?? empty;
  }
}
