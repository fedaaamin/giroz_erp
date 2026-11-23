import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/kpi/data/models/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/data/repos/employee_kpi_repository.dart';
import 'package:giroz_erp/features/kpi/data/repos/manager_kpi_repository.dart';

enum KpiEmployeeCyclesStatus { ready, loading, failure }

class KpiEmployeeCyclesState extends Equatable {
  const KpiEmployeeCyclesState({
    this.status = KpiEmployeeCyclesStatus.ready,
    this.scores = const [],
    this.errorMessage,
  });

  final KpiEmployeeCyclesStatus status;
  final List<ManagerKpiScore> scores;
  final String? errorMessage;

  bool get isLoading => status == KpiEmployeeCyclesStatus.loading;

  KpiEmployeeCyclesState copyWith({
    KpiEmployeeCyclesStatus? status,
    List<ManagerKpiScore>? scores,
    String? errorMessage,
    bool clearError = false,
  }) {
    return KpiEmployeeCyclesState(
      status: status ?? this.status,
      scores: scores ?? this.scores,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, scores, errorMessage];
}

/// Cycles list for one employee (self or team member).
class KpiEmployeeCyclesCubit extends Cubit<KpiEmployeeCyclesState> {
  KpiEmployeeCyclesCubit({
    required EmployeeKpiRepository employeeRepository,
    required ManagerKpiRepository managerRepository,
    required List<ManagerKpiScore> initialScores,
  }) : _employeeRepository = employeeRepository,
       _managerRepository = managerRepository,
       super(KpiEmployeeCyclesState(scores: initialScores));

  final EmployeeKpiRepository _employeeRepository;
  final ManagerKpiRepository _managerRepository;

  Future<void> reloadMyScores() async {
    emit(
      state.copyWith(status: KpiEmployeeCyclesStatus.loading, clearError: true),
    );
    try {
      final items = await _employeeRepository.getScores();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: KpiEmployeeCyclesStatus.ready,
          scores: items
              .map(ManagerKpiScore.fromListItem)
              .toList(growable: false),
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: KpiEmployeeCyclesStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: KpiEmployeeCyclesStatus.failure,
          errorMessage: 'Failed to reload KPI scores',
        ),
      );
    }
  }

  Future<void> reloadEmployeeScores(String employeeId) async {
    emit(
      state.copyWith(status: KpiEmployeeCyclesStatus.loading, clearError: true),
    );
    try {
      final employees = await _managerRepository.getEmployees();
      if (isClosed) return;
      for (final employee in employees) {
        if (employee.id != employeeId) continue;
        emit(
          state.copyWith(
            status: KpiEmployeeCyclesStatus.ready,
            scores: List<ManagerKpiScore>.from(employee.scores),
          ),
        );
        return;
      }
      emit(
        state.copyWith(status: KpiEmployeeCyclesStatus.ready, scores: const []),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: KpiEmployeeCyclesStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: KpiEmployeeCyclesStatus.failure,
          errorMessage: 'Failed to reload KPI scores',
        ),
      );
    }
  }
}
