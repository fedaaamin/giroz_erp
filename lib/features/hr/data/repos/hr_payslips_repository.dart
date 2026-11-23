import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/features/hr/data/models/payroll/payslip_models.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repo_helpers.dart';

class HrPayslipsRepository {
  HrPayslipsRepository(this._client);

  final ApiClient _client;

  Future<PagedPayslipsModel> getPayslips({
    int? year,
    int? month,
    int pageNumber = 1,
    int pageSize = 50,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.payslips,
      queryParameters: {
        'Year': ?year,
        'Month': ?month,
        'PageNumber': pageNumber,
        'PageSize': pageSize,
      },
    );
    return hrRequireData(
      res.data,
      PagedPayslipsModel.fromJson,
      empty: const PagedPayslipsModel(),
    );
  }

  Future<PayslipDetailModel> getPayslipById(int id) async {
    final res = await _client.get<Map<String, dynamic>>(
      ApiConfig.payslipById(id),
    );
    return hrRequireData(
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
      queryParameters: year == null ? null : {'year': year},
    );
    return hrRequireData(
      res.data,
      YearlyPayslipSummaryModel.fromJson,
      empty: const YearlyPayslipSummaryModel(),
    );
  }
}
