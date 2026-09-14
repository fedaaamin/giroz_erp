import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/kpi/domain/entities/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/domain/usecases/manager_kpi_usecases.dart';

enum ManagerKpiListStatus { initial, loading, ready, failure }

class ManagerKpiListState extends Equatable {
  const ManagerKpiListState({
    this.status = ManagerKpiListStatus.initial,
    this.employees = const [],
    this.query = '',
    this.position,
    this.department,
    this.searchOpen = false,
    this.errorMessage,
  });

  final ManagerKpiListStatus status;
  final List<ManagerKpiEmployee> employees;
  final String query;
  final String? position;
  final String? department;
  final bool searchOpen;
  final String? errorMessage;

  bool get isLoading => status == ManagerKpiListStatus.loading;

  List<String> get positions {
    final set = <String>{};
    for (final e in employees) {
      final p = e.position.trim();
      if (p.isNotEmpty) set.add(p);
    }
    final list = set.toList()..sort();
    return list;
  }

  List<String> get departments {
    final set = <String>{};
    for (final e in employees) {
      final d = e.department.trim();
      if (d.isNotEmpty) set.add(d);
    }
    final list = set.toList()..sort();
    return list;
  }

  List<ManagerKpiEmployee> get visible {
    final q = query.trim().toLowerCase();
    return employees.where((e) {
      if (position != null && e.position != position) return false;
      if (department != null && e.department != department) return false;
      if (q.isEmpty) return true;
      return e.name.toLowerCase().contains(q) ||
          e.department.toLowerCase().contains(q) ||
          e.position.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  ManagerKpiListState copyWith({
    ManagerKpiListStatus? status,
    List<ManagerKpiEmployee>? employees,
    String? query,
    String? position,
    String? department,
    bool? searchOpen,
    String? errorMessage,
    bool clearPosition = false,
    bool clearDepartment = false,
  }) {
    return ManagerKpiListState(
      status: status ?? this.status,
      employees: employees ?? this.employees,
      query: query ?? this.query,
      position: clearPosition ? null : (position ?? this.position),
      department: clearDepartment ? null : (department ?? this.department),
      searchOpen: searchOpen ?? this.searchOpen,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [status, employees, query, position, department, searchOpen, errorMessage];
}

class ManagerKpiListCubit extends Cubit<ManagerKpiListState> {
  ManagerKpiListCubit({required GetManagerKpiEmployees getEmployees})
      : _getEmployees = getEmployees,
        super(const ManagerKpiListState());

  final GetManagerKpiEmployees _getEmployees;

  Future<void> load() async {
    emit(state.copyWith(status: ManagerKpiListStatus.loading));
    try {
      final items = await _getEmployees();
      emit(
        state.copyWith(
          status: ManagerKpiListStatus.ready,
          employees: items,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ManagerKpiListStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void setQuery(String q) => emit(state.copyWith(query: q));

  void setPosition(String? value) => emit(
        state.copyWith(
          position: value,
          clearPosition: value == null,
        ),
      );

  void setDepartment(String? value) => emit(
        state.copyWith(
          department: value,
          clearDepartment: value == null,
        ),
      );

  void resetFilters() => emit(
        state.copyWith(
          query: '',
          clearPosition: true,
          clearDepartment: true,
        ),
      );

  void toggleSearch() {
    final open = !state.searchOpen;
    if (open) {
      emit(state.copyWith(searchOpen: true));
      return;
    }
    emit(
      state.copyWith(
        searchOpen: false,
        query: '',
        clearPosition: true,
        clearDepartment: true,
      ),
    );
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
  ManagerKpiDetailCubit({
    required GetManagerKpiEmployeeById getEmployeeById,
    required GetManagerKpiScore getScore,
    required UpdateManagerKpiAttribute updateAttribute,
    required ConfirmManagerKpiScore confirmScore,
  })  : _getEmployeeById = getEmployeeById,
        _getScore = getScore,
        _updateAttribute = updateAttribute,
        _confirmScore = confirmScore,
        super(const ManagerKpiDetailState());

  final GetManagerKpiEmployeeById _getEmployeeById;
  final GetManagerKpiScore _getScore;
  final UpdateManagerKpiAttribute _updateAttribute;
  final ConfirmManagerKpiScore _confirmScore;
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
      final emp = await _getEmployeeById(employeeId);
      final score =
          await _getScore(employeeId: employeeId, scoreId: scoreId);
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
      final emp = await _updateAttribute(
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
      final emp = await _confirmScore(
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
