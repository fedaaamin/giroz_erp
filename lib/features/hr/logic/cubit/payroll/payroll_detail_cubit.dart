import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/features/hr/data/models/payroll/payroll.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_payroll_repository.dart';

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
    Optional<String>? errorMessage,
  }) {
    return PayrollDetailState(
      status: status ?? this.status,
      period: period ?? this.period,
      errorMessage: errorMessage != null
          ? errorMessage.value
          : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, period, errorMessage];
}

class PayrollDetailCubit extends Cubit<PayrollDetailState> {
  PayrollDetailCubit({required HrPayrollRepository repository})
    : _repository = repository,
      super(const PayrollDetailState());

  final HrPayrollRepository _repository;

  Future<void> load(String periodId) async {
    emit(
      state.copyWith(
        status: PayrollDetailStatus.loading,
        errorMessage: const Optional(null),
      ),
    );
    try {
      final period = await _repository.getPayrollPeriodById(periodId);
      if (period == null) {
        emit(
          state.copyWith(
            status: PayrollDetailStatus.failure,
            errorMessage: const Optional('Payroll not found'),
          ),
        );
        return;
      }
      emit(state.copyWith(status: PayrollDetailStatus.ready, period: period));
    } on ApiException catch (error) {
      emit(
        state.copyWith(
          status: PayrollDetailStatus.failure,
          errorMessage: Optional(error.message),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: PayrollDetailStatus.failure,
          errorMessage: const Optional('Failed to load payroll details'),
        ),
      );
    }
  }
}
