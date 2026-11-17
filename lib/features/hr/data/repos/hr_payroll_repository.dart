import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/features/hr/data/models/payroll/payroll.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repo_helpers.dart';

class HrPayrollRepository {
  HrPayrollRepository(this._client);

  final ApiClient _client;

  Future<List<PayrollPeriod>> getPayrollPeriods() async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.payslipsTeam,
      queryParameters: {
        'PageNumber': 1,
        'PageSize': 50,
      },
    );
    final page = hrRequireData(
      res.data,
      PagedPayrollPeriodsModel.fromJson,
      empty: const PagedPayrollPeriodsModel(),
    );
    return List.unmodifiable(page.items);
  }

  Future<PayrollPeriod?> getPayrollPeriodById(String id) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.payslipsTeamById(id),
    );
    final period = hrRequireData(
      res.data,
      PayrollPeriod.fromJson,
      empty: PayrollPeriod(
        id: '',
        name: '',
        startDate: DateTime(1970),
        endDate: DateTime(1970),
        totalGrossSalary: 0,
        totalTaxes: 0,
        totalBonuses: 0,
        totalDeduction: 0,
        totalNetSalary: 0,
      ),
    );
    if (period.id.isEmpty) return null;
    return period;
  }
}
