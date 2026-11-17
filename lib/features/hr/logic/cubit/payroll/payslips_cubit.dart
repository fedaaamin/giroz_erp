import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_payslips_repository.dart';
import 'package:giroz_erp/features/hr/data/models/payroll/payslip_models.dart';

enum PayslipsStatus { initial, loading, ready, failure }

class PayslipsState extends Equatable {
  const PayslipsState({
    this.status = PayslipsStatus.initial,
    this.items = const [],
    this.yearly,
    this.year,
    this.month,
    this.errorMessage,
  });

  final PayslipsStatus status;
  final List<PayslipListItemModel> items;
  final YearlyPayslipSummaryModel? yearly;
  final int? year;
  /// 1–12, or null = all months.
  final int? month;
  final String? errorMessage;

  bool get isLoading => status == PayslipsStatus.loading;
  bool get hasError => status == PayslipsStatus.failure;

  PayslipsState copyWith({
    PayslipsStatus? status,
    List<PayslipListItemModel>? items,
    YearlyPayslipSummaryModel? yearly,
    int? year,
    Optional<int>? month,
    Optional<String>? errorMessage,
  }) {
    return PayslipsState(
      status: status ?? this.status,
      items: items ?? this.items,
      yearly: yearly ?? this.yearly,
      year: year ?? this.year,
      month: month != null ? month.value : this.month,
      errorMessage:
          errorMessage != null ? errorMessage.value : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, items, yearly, year, month, errorMessage];
}

class PayslipsCubit extends Cubit<PayslipsState> {
  PayslipsCubit({required HrPayslipsRepository remote})
      : _remote = remote,
        super(PayslipsState(year: DateTime.now().year));

  final HrPayslipsRepository _remote;

  Future<void> load({int? year, Optional<int>? month}) async {
    final y = year ?? state.year ?? DateTime.now().year;
    final m = month != null ? month.value : state.month;
    emit(
      state.copyWith(
        status: PayslipsStatus.loading,
        year: y,
        month: Optional(m),
        errorMessage: const Optional(null),
      ),
    );
    try {
      final page = await _remote.getPayslips(
        year: y,
        month: m,
        pageSize: 100,
      );
      YearlyPayslipSummaryModel? yearly;
      try {
        yearly = await _remote.getPayslipsYearlySummary(year: y);
      } catch (_) {
        yearly = null;
      }
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PayslipsStatus.ready,
          items: page.items,
          yearly: yearly,
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PayslipsStatus.failure,
          errorMessage: Optional(e.message),
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PayslipsStatus.failure,
          errorMessage: const Optional('Failed to load payslips'),
        ),
      );
    }
  }

  Future<void> setMonth(int? month) => load(month: Optional(month));
}
