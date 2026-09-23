import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_score_models.dart';
import 'package:giroz_erp/features/kpi/data/repos/employee_kpi_repository.dart';

enum KpiScoresStatus { initial, loading, ready, failure }

class KpiScoresState extends Equatable {
  const KpiScoresState({
    this.status = KpiScoresStatus.initial,
    this.items = const [],
    this.errorMessage,
  });

  final KpiScoresStatus status;
  final List<KpiScoreListItemModel> items;
  final String? errorMessage;

  bool get isLoading => status == KpiScoresStatus.loading;
  bool get hasError => status == KpiScoresStatus.failure;

  KpiScoresState copyWith({
    KpiScoresStatus? status,
    List<KpiScoreListItemModel>? items,
    String? errorMessage,
    bool clearError = false,
  }) {
    return KpiScoresState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, items, errorMessage];
}

class KpiScoresCubit extends Cubit<KpiScoresState> {
  KpiScoresCubit({required EmployeeKpiRepository repository})
      : _repository = repository,
        super(const KpiScoresState());

  final EmployeeKpiRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: KpiScoresStatus.loading, clearError: true));
    try {
      final items = await _repository.getScores();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: KpiScoresStatus.ready,
          items: items,
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: KpiScoresStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: KpiScoresStatus.failure,
          errorMessage: 'Failed to load KPI scores',
        ),
      );
    }
  }
}
