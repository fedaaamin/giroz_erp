import 'package:giroz_erp/features/dashboard/data/datasources/local_datasource.dart';
import 'package:giroz_erp/features/dashboard/data/models/dashboard_metrics.dart';
import 'package:giroz_erp/features/dashboard/data/repos/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._local);

  final DashboardLocalDataSource _local;

  @override
  Future<DashboardMetrics> getMetrics() => _local.getMetrics();
}
