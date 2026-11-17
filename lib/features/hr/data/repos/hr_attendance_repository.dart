import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/api_response.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance_filter_lookups.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance_models.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance_tracking_model.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repo_helpers.dart';

class HrAttendanceRepository {
  HrAttendanceRepository(this._client);

  final ApiClient _client;

  Future<AttendanceTodayModel?> getAttendanceToday() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.attendanceToday,
    );
    final body = res.data;
    if (body == null) return null;
    final parsed = ApiResponse.fromJson(body, (raw) {
      if (raw == null) return null;
      return AttendanceTodayModel.fromJson(
        Map<String, dynamic>.from(raw as Map),
      );
    });
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data;
  }

  Future<AttendanceTrackingModel> getAttendanceTracking({
    int? payrollId,
    int? departmentId,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.attendanceTracking,
      queryParameters: {
        'PayrollId': ?payrollId,
        'DepartmentId': ?departmentId,
      },
    );
    return hrRequireData(
      res.data,
      AttendanceTrackingModel.fromJson,
      empty: const AttendanceTrackingModel(),
    );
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
    return hrRequireData(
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
    return hrRequireData(
      res.data,
      PagedAttendanceHistory.fromJson,
      empty: const PagedAttendanceHistory(),
    );
  }

  Future<AttendanceFilterLookups> getAttendanceFilterLookups() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.attendanceFiltersLookup,
    );
    return hrRequireData(
      res.data,
      AttendanceFilterLookups.fromJson,
      empty: const AttendanceFilterLookups(),
    );
  }

  Future<PagedTeamAttendanceHistory> getTeamAttendanceHistory({
    DateTime? startDate,
    DateTime? endDate,
    String? employeeId,
    int? departmentId,
    String? status,
    int pageNumber = 1,
    int pageSize = 100,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.attendanceTeamHistory,
      queryParameters: {
        if (startDate != null) 'startDate': hrFormatDateYmd(startDate),
        if (endDate != null) 'endDate': hrFormatDateYmd(endDate),
        if (employeeId != null && employeeId.trim().isNotEmpty)
          'employeeId': employeeId.trim(),
        'departmentId': ?departmentId,
        if (status != null && status.trim().isNotEmpty) 'status': status.trim(),
        'pageNumber': pageNumber,
        'pageSize': pageSize,
      },
    );
    return hrRequireData(
      res.data,
      PagedTeamAttendanceHistory.fromJson,
      empty: const PagedTeamAttendanceHistory(),
    );
  }

  Future<GeofenceStatusModel> validateLocation({
    required double latitude,
    required double longitude,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.attendanceValidateLocation,
      queryParameters: {'latitude': latitude, 'longitude': longitude},
    );
    return hrRequireData(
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
        'DeviceId': ?deviceId,
        'Notes': ?notes,
      },
    );
    return hrRequireData(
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
        'DeviceId': ?deviceId,
        'Notes': ?notes,
      },
    );
    return hrRequireData(
      res.data,
      AttendanceTodayModel.fromJson,
      empty: const AttendanceTodayModel(),
    );
  }
}
