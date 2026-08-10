import 'package:giroz_erp/features/dashboard/domain/entities/dashboard_metrics.dart';
import 'package:giroz_erp/features/dashboard/domain/repositories/dashboard_repository.dart';

class GetDashboardMetrics {
  const GetDashboardMetrics(this._repository);

  final DashboardRepository _repository;

  Future<DashboardMetrics> call() => _repository.getMetrics();
}
