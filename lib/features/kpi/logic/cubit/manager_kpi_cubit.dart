import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_filter_lookups.dart';
import 'package:giroz_erp/features/kpi/data/models/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/data/repos/manager_kpi_repository.dart';

enum ManagerKpiListStatus { initial, loading, ready, failure }

class ManagerKpiListState extends Equatable {
  const ManagerKpiListState({
    this.status = ManagerKpiListStatus.initial,
    this.employees = const [],
    this.query = '',
    this.employeeId,
    this.statusId,
    this.cycleId,
    this.lookups = const KpiFilterLookups(),
    this.lookupsLoading = false,
    this.lookupsLoaded = false,
    this.errorMessage,
  });

  final ManagerKpiListStatus status;
  final List<ManagerKpiEmployee> employees;
  final String query;
  final String? employeeId;
  final int? statusId;
  final String? cycleId;
  final KpiFilterLookups lookups;
  final bool lookupsLoading;
  final bool lookupsLoaded;
  final String? errorMessage;

  bool get isLoading => status == ManagerKpiListStatus.loading;

  bool get hasActiveFilters =>
      query.trim().isNotEmpty ||
      employeeId != null ||
      statusId != null ||
      cycleId != null;

  List<ManagerKpiEmployee> get visible => employees;

  ManagerKpiListState copyWith({
    ManagerKpiListStatus? status,
    List<ManagerKpiEmployee>? employees,
    String? query,
    String? employeeId,
    bool clearEmployeeId = false,
    int? statusId,
    bool clearStatusId = false,
    String? cycleId,
    bool clearCycleId = false,
    KpiFilterLookups? lookups,
    bool? lookupsLoading,
    bool? lookupsLoaded,
    String? errorMessage,
  }) {
    return ManagerKpiListState(
      status: status ?? this.status,
      employees: employees ?? this.employees,
      query: query ?? this.query,
      employeeId: clearEmployeeId ? null : (employeeId ?? this.employeeId),
      statusId: clearStatusId ? null : (statusId ?? this.statusId),
      cycleId: clearCycleId ? null : (cycleId ?? this.cycleId),
      lookups: lookups ?? this.lookups,
      lookupsLoading: lookupsLoading ?? this.lookupsLoading,
      lookupsLoaded: lookupsLoaded ?? this.lookupsLoaded,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        employees,
        query,
        employeeId,
        statusId,
        cycleId,
        lookups,
        lookupsLoading,
        lookupsLoaded,
        errorMessage,
      ];
}

class ManagerKpiListCubit extends Cubit<ManagerKpiListState> {
  ManagerKpiListCubit({required ManagerKpiRepository repository})
      : _repository = repository,
        super(const ManagerKpiListState());

  final ManagerKpiRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: ManagerKpiListStatus.loading));
    try {
      final items = await _repository.getEmployees(
        employeeId: state.employeeId,
        statusId: state.statusId,
        cycleId: state.cycleId,
        search: state.query,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ManagerKpiListStatus.ready,
          employees: items,
          errorMessage: null,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ManagerKpiListStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> loadFilterLookups({bool force = false}) async {
    if (isClosed) return;
    if (!force && (state.lookupsLoaded || state.lookupsLoading)) return;
    emit(state.copyWith(lookupsLoading: true));
    try {
      final lookups = await _repository.getFilterLookups();
      if (isClosed) return;
      emit(
        state.copyWith(
          lookups: lookups,
          lookupsLoading: false,
          lookupsLoaded: true,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(lookupsLoading: false));
    }
  }

  Future<void> applyFilters({
    required String query,
    String? employeeId,
    int? statusId,
    String? cycleId,
  }) async {
    emit(
      state.copyWith(
        query: query,
        employeeId: employeeId,
        clearEmployeeId: employeeId == null,
        statusId: statusId,
        clearStatusId: statusId == null,
        cycleId: cycleId,
        clearCycleId: cycleId == null,
      ),
    );
    await load();
  }

  Future<void> resetFilters() async {
    emit(
      state.copyWith(
        query: '',
        clearEmployeeId: true,
        clearStatusId: true,
        clearCycleId: true,
      ),
    );
    await load();
  }
}

enum ManagerKpiDetailStatus { initial, loading, ready, failure, saving }

class ManagerKpiDetailState extends Equatable {
  const ManagerKpiDetailState({
    this.status = ManagerKpiDetailStatus.initial,
    this.employee,
    this.score,
    this.errorMessage,
    this.actionMessage,
  });

  final ManagerKpiDetailStatus status;
  final ManagerKpiEmployee? employee;
  final ManagerKpiScore? score;
  final String? errorMessage;
  final String? actionMessage;

  bool get isLoading =>
      status == ManagerKpiDetailStatus.loading && score == null;
  bool get isSaving => status == ManagerKpiDetailStatus.saving;

  bool get canEdit => score != null;

  ManagerKpiDetailState copyWith({
    ManagerKpiDetailStatus? status,
    ManagerKpiEmployee? employee,
    ManagerKpiScore? score,
    String? errorMessage,
    String? actionMessage,
    bool clearMessages = false,
  }) {
    return ManagerKpiDetailState(
      status: status ?? this.status,
      employee: employee ?? this.employee,
      score: score ?? this.score,
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
      actionMessage:
          clearMessages ? null : (actionMessage ?? this.actionMessage),
    );
  }

  @override
  List<Object?> get props =>
      [status, employee, score, errorMessage, actionMessage];
}

class ManagerKpiDetailCubit extends Cubit<ManagerKpiDetailState> {
  ManagerKpiDetailCubit({required ManagerKpiRepository repository})
      : _repository = repository,
        super(const ManagerKpiDetailState());

  final ManagerKpiRepository _repository;
  late String _employeeId;
  late String _scoreId;

  Future<void> load({
    required String employeeId,
    required String scoreId,
  }) async {
    _employeeId = employeeId;
    _scoreId = scoreId;
    emit(state.copyWith(status: ManagerKpiDetailStatus.loading));
    try {
      final emp = await _repository.getEmployeeById(employeeId);
      final score =
          await _repository.getScore(employeeId: employeeId, scoreId: scoreId);
      if (emp == null || score == null) {
        emit(
          state.copyWith(
            status: ManagerKpiDetailStatus.failure,
            errorMessage: 'KPI not found',
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          status: ManagerKpiDetailStatus.ready,
          employee: emp,
          score: score,
          clearMessages: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ManagerKpiDetailStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> saveAttribute(ManagerKpiAttribute attribute) async {
    if (!state.canEdit) return;
    emit(state.copyWith(status: ManagerKpiDetailStatus.saving));
    try {
      final emp = await _repository.updateAttribute(
        employeeId: _employeeId,
        scoreId: _scoreId,
        attribute: attribute,
      );
      final score = emp.scores.firstWhere((s) => s.id == _scoreId);
      emit(
        state.copyWith(
          status: ManagerKpiDetailStatus.ready,
          employee: emp,
          score: score,
          actionMessage: 'Saved',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ManagerKpiDetailStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> confirm() async {
    if (!state.canEdit) return;
    emit(state.copyWith(status: ManagerKpiDetailStatus.saving));
    try {
      final emp = await _repository.confirmScore(
        employeeId: _employeeId,
        scoreId: _scoreId,
      );
      final score = emp.scores.firstWhere((s) => s.id == _scoreId);
      emit(
        state.copyWith(
          status: ManagerKpiDetailStatus.ready,
          employee: emp,
          score: score,
          actionMessage: 'Confirmed',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ManagerKpiDetailStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> reload() =>
      load(employeeId: _employeeId, scoreId: _scoreId);
}
