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
