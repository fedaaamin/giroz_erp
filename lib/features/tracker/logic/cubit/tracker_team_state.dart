import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';

class TrackerTeamState extends Equatable {
  const TrackerTeamState({
    this.status = TrackerLoadStatus.initial,
    this.positions = const [],
    this.kpis,
    this.errorMessage,
  });

  final TrackerLoadStatus status;
  final List<RepPosition> positions;
  final KpiSnapshot? kpis;
  final String? errorMessage;

  bool get isLoading => status == TrackerLoadStatus.loading;

  TrackerTeamState copyWith({
    TrackerLoadStatus? status,
    List<RepPosition>? positions,
    KpiSnapshot? kpis,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TrackerTeamState(
      status: status ?? this.status,
      positions: positions ?? this.positions,
      kpis: kpis ?? this.kpis,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, positions, kpis, errorMessage];
}
