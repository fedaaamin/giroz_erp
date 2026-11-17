import 'package:giroz_erp/features/kpi/data/repos/employee_kpi_repository.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_score_detail_cubit.dart';

/// Employee self-service KPI detail (load + feedback).
class EmployeeKpiScoreDetailCubit extends KpiScoreDetailCubit {
  EmployeeKpiScoreDetailCubit({required EmployeeKpiRepository repository})
      : super(
          fetchDetail: repository.getById,
          submitFeedback: repository.submitFeedback,
        );
}
