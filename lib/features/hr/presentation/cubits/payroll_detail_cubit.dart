import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/hr/domain/entities/payroll.dart';
import 'package:giroz_erp/features/hr/domain/usecases/hr_usecases.dart';

enum PayrollDetailStatus { initial, loading, ready, failure }

class PayrollDetailState extends Equatable {
  const PayrollDetailState({
    this.status = PayrollDetailStatus.initial,
    this.period,
    this.canEdit = false,
    this.selectedIds = const {},
    this.errorMessage,
    this.actionMessage,
  });

  final PayrollDetailStatus status;
  final PayrollPeriod? period;
  final bool canEdit;
  final Set<String> selectedIds;
  final String? errorMessage;
  final String? actionMessage;

  bool get isLoading => status == PayrollDetailStatus.loading;

  PayrollDetailState copyWith({
    PayrollDetailStatus? status,
    PayrollPeriod? period,
    bool? canEdit,
    Set<String>? selectedIds,
    String? errorMessage,
    String? actionMessage,
    bool clearError = false,
    bool clearAction = false,
  }) {
    return PayrollDetailState(
      status: status ?? this.status,
      period: period ?? this.period,
      canEdit: canEdit ?? this.canEdit,
      selectedIds: selectedIds ?? this.selectedIds,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      actionMessage: clearAction ? null : (actionMessage ?? this.actionMessage),
    );
  }

  @override
  List<Object?> get props =>
      [status, period, canEdit, selectedIds, errorMessage, actionMessage];
}

class PayrollDetailCubit extends Cubit<PayrollDetailState> {
  PayrollDetailCubit({
    required GetPayrollPeriodById getById,
    required GetPayrollPeriods getPeriods,
    required UpdatePayrollEmployeeLine updateLine,
    required ConfirmPayrollLines confirmLines,
  })  : _getById = getById,
        _getPeriods = getPeriods,
        _updateLine = updateLine,
        _confirmLines = confirmLines,
        super(const PayrollDetailState());

  final GetPayrollPeriodById _getById;
  final GetPayrollPeriods _getPeriods;
  final UpdatePayrollEmployeeLine _updateLine;
  final ConfirmPayrollLines _confirmLines;

  Future<void> load(String periodId) async {
    emit(state.copyWith(status: PayrollDetailStatus.loading, clearError: true));
    try {
      final periods = await _getPeriods();
      final latestId = periods.isEmpty ? null : periods.first.id;
      final period = await _getById(periodId);
      if (period == null) {
        emit(
          state.copyWith(
            status: PayrollDetailStatus.failure,
            errorMessage: 'Payroll not found',
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          status: PayrollDetailStatus.ready,
          period: period,
          canEdit: period.id == latestId,
          selectedIds: const {},
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: PayrollDetailStatus.failure,
          errorMessage: 'Failed to load payroll details',
        ),
      );
    }
  }

  void toggleSelect(String lineId) {
    if (!state.canEdit) return;
    final next = {...state.selectedIds};
    if (next.contains(lineId)) {
      next.remove(lineId);
    } else {
      next.add(lineId);
    }
    emit(state.copyWith(selectedIds: next));
  }

  void toggleSelectAll(bool select) {
    if (!state.canEdit || state.period == null) return;
    emit(
      state.copyWith(
        selectedIds: select
            ? state.period!.lines.map((e) => e.id).toSet()
            : const {},
      ),
    );
  }

  Future<void> saveLine(PayrollEmployeeLine line) async {
    final period = state.period;
    if (period == null || !state.canEdit) return;
    try {
      final updated = await _updateLine(periodId: period.id, line: line);
      emit(
        state.copyWith(
          period: updated,
          actionMessage: 'Employee payroll updated',
          clearError: true,
        ),
      );
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Failed to update employee'));
    }
  }

  Future<void> confirmSelected() async {
    final period = state.period;
    if (period == null || !state.canEdit || state.selectedIds.isEmpty) return;
    try {
      final updated = await _confirmLines(
        periodId: period.id,
        lineIds: state.selectedIds,
      );
      emit(
        state.copyWith(
          period: updated,
          selectedIds: const {},
          actionMessage: 'Selected payroll confirmed',
          clearError: true,
        ),
      );
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Failed to confirm'));
    }
  }
}
