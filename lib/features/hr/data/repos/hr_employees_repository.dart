import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/api_response.dart';
import 'package:giroz_erp/features/hr/data/models/employee/employee.dart';
import 'package:giroz_erp/features/hr/data/models/employee/employee_filter_lookups.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repo_helpers.dart';
import 'package:giroz_erp/features/profile/data/models/user_profile.dart';

class HrEmployeesRepository {
  HrEmployeesRepository(this._client);

  final ApiClient _client;

  Future<List<Employee>> getEmployees({
    int? departmentId,
    int? positionId,
    String? search,
  }) async {
    final trimmedSearch = search?.trim();
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.profileTeam,
      queryParameters: {
        'DepartmentId': ?departmentId,
        'PositionId': ?positionId,
        if (trimmedSearch != null && trimmedSearch.isNotEmpty)
          'Search': trimmedSearch,
      },
    );
    final body = res.data;
    if (body == null) return const [];

    final envelope = ApiEnvelope.unwrapNestedResult(body);
    final parsed = ApiResponse.fromJson(envelope, (raw) {
      if (raw is! List) return const <Employee>[];
      return [
        for (final item in raw)
          if (item is Map)
            Employee.fromTeamJson(Map<String, dynamic>.from(item)),
      ];
    });
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
    return List.unmodifiable(parsed.data ?? const <Employee>[]);
  }

  Future<EmployeeFilterLookups> getEmployeeFilterLookups() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.profileFiltersLookup,
    );
    return hrRequireData(
      res.data,
      EmployeeFilterLookups.fromJson,
      empty: const EmployeeFilterLookups(),
    );
  }

  Future<UserProfile> getTeamEmployeeProfile(String employeeId) async {
    final id = employeeId.trim();
    if (id.isEmpty) {
      throw const ApiException(message: 'Employee id is required');
    }
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.profileTeamById(id),
    );
    return hrRequireData(
      res.data,
      UserProfile.fromJson,
      empty: UserProfile.fromJson(const {}),
    );
  }
}
