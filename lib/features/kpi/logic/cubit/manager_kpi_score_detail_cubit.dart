import 'package:giroz_erp/features/kpi/data/repos/manager_kpi_repository.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_score_detail_cubit.dart';

/// Manager review KPI detail (load + save + confirm).
class ManagerKpiScoreDetailCubit extends KpiScoreDetailCubit {
  ManagerKpiScoreDetailCubit({required ManagerKpiRepository repository})
      : super(
          fetchDetail: repository.getScoreDetail,
          saveDetail: repository.saveScoreDetail,
          confirmDetail: repository.confirmScoreDetail,
        );
}
