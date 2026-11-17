import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/dashboard_summary_model.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_overview.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repo_helpers.dart';

class HrDashboardRepository {
  HrDashboardRepository(this._client);

  final ApiClient _client;

  Future<DashboardSummaryModel> getProfileDashboard() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.profileDashboard,
    );
    return hrRequireData(
      res.data,
      DashboardSummaryModel.fromJson,
      empty: const DashboardSummaryModel(),
    );
  }

  Future<HrDashboardFilterLookups> getDashboardFilterLookups() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.hrDashboardFiltersLookup,
    );
    return hrRequireData(
      res.data,
      HrDashboardFilterLookups.fromJson,
      empty: const HrDashboardFilterLookups(),
    );
  }

  Future<HrDashboardOverview> getDashboard({
    String? dateRangeType,
    DateTime? from,
    DateTime? to,
    int? payrollId,
    int? departmentId,
    String? employeeId,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.hrDashboard,
      queryParameters: {
        if (dateRangeType != null && dateRangeType.trim().isNotEmpty)
          'DateRangeType': dateRangeType.trim(),
        if (from != null) 'From': hrFormatDateYmd(from),
        if (to != null) 'To': hrFormatDateYmd(to),
        'PayrollId': ?payrollId,
        'DepartmentId': ?departmentId,
        if (employeeId != null && employeeId.trim().isNotEmpty)
          'EmployeeId': employeeId.trim(),
      },
    );
    return hrRequireData(
      res.data,
      HrDashboardOverview.fromJson,
      empty: const HrDashboardOverview(),
    );
  }
}
