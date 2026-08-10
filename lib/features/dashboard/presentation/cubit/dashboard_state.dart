import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/dashboard/domain/entities/dashboard_metrics.dart';

enum DashboardStatus { initial, loading, success, failure }

class DashboardState extends Equatable {
  const DashboardState({
    this.status = DashboardStatus.initial,
    this.metrics,
    this.errorMessage,
  });

  final DashboardStatus status;
  final DashboardMetrics? metrics;
  final String? errorMessage;

  bool get isLoading => status == DashboardStatus.loading;

  DashboardState copyWith({
    DashboardStatus? status,
    DashboardMetrics? metrics,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DashboardState(
      status: status ?? this.status,
      metrics: metrics ?? this.metrics,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, metrics, errorMessage];
}
