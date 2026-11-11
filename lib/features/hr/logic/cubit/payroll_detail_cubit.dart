import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/hr/data/models/payroll.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repository.dart';

enum PayrollDetailStatus { initial, loading, ready, failure }

class PayrollDetailState extends Equatable {
  const PayrollDetailState({
    this.status = PayrollDetailStatus.initial,
    this.period,
    this.errorMessage,
  });

  final PayrollDetailStatus status;
  final PayrollPeriod? period;
  final String? errorMessage;

  bool get isLoading => status == PayrollDetailStatus.loading;

  PayrollDetailState copyWith({
    PayrollDetailStatus? status,
    PayrollPeriod? period,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PayrollDetailState(
      status: status ?? this.status,
      period: period ?? this.period,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, period, errorMessage];
}

class PayrollDetailCubit extends Cubit<PayrollDetailState> {
  PayrollDetailCubit({required HrRepository repository})
      : _repository = repository,
        super(const PayrollDetailState());

  final HrRepository _repository;

  Future<void> load(String periodId) async {
    emit(state.copyWith(status: PayrollDetailStatus.loading, clearError: true));
    try {
      final period = await _repository.getPayrollPeriodById(periodId);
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
}
