import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_payslips_repository.dart';
import 'package:giroz_erp/features/hr/data/models/payroll/payslip_models.dart';

enum PayslipDetailStatus { initial, loading, ready, failure }

class PayslipDetailState extends Equatable {
  const PayslipDetailState({
    this.status = PayslipDetailStatus.initial,
    this.detail,
    this.errorMessage,
  });

  final PayslipDetailStatus status;
  final PayslipDetailModel? detail;
  final String? errorMessage;

  bool get isLoading => status == PayslipDetailStatus.loading;
  bool get hasError => status == PayslipDetailStatus.failure;

  PayslipDetailState copyWith({
    PayslipDetailStatus? status,
    PayslipDetailModel? detail,
    Optional<String>? errorMessage,
  }) {
    return PayslipDetailState(
      status: status ?? this.status,
      detail: detail ?? this.detail,
      errorMessage: errorMessage != null
          ? errorMessage.value
          : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, detail, errorMessage];
}

class PayslipDetailCubit extends Cubit<PayslipDetailState> {
  PayslipDetailCubit({required HrPayslipsRepository remote})
    : _remote = remote,
      super(const PayslipDetailState());

  final HrPayslipsRepository _remote;
  int? _id;

  Future<void> load(int id) async {
    _id = id;
    emit(
      state.copyWith(
        status: PayslipDetailStatus.loading,
        errorMessage: const Optional(null),
      ),
    );
    try {
      final detail = await _remote.getPayslipById(id);
      if (isClosed) return;
      emit(state.copyWith(status: PayslipDetailStatus.ready, detail: detail));
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PayslipDetailStatus.failure,
          errorMessage: Optional(e.message),
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PayslipDetailStatus.failure,
          errorMessage: const Optional('Failed to load payslip'),
        ),
      );
    }
  }

  Future<void> reload() async {
    final id = _id;
    if (id == null) return;
    await load(id);
  }
}
