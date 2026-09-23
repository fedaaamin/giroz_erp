import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/datasources/hr_remote_datasource.dart';
import 'package:giroz_erp/features/hr/data/models/payslip_models.dart';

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
    int? month,
    String? errorMessage,
    bool clearError = false,
    bool clearMonth = false,
  }) {
    return PayslipsState(
      status: status ?? this.status,
      items: items ?? this.items,
      yearly: yearly ?? this.yearly,
      year: year ?? this.year,
      month: clearMonth ? null : (month ?? this.month),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, items, yearly, year, month, errorMessage];
}

class PayslipsCubit extends Cubit<PayslipsState> {
  PayslipsCubit({required HrRemoteDataSource remote})
      : _remote = remote,
        super(PayslipsState(year: DateTime.now().year));

  final HrRemoteDataSource _remote;

  Future<void> load({int? year, int? month, bool clearMonth = false}) async {
    final y = year ?? state.year ?? DateTime.now().year;
    final m = clearMonth ? null : (month ?? state.month);
    emit(
      state.copyWith(
        status: PayslipsStatus.loading,
        year: y,
        month: m,
        clearMonth: clearMonth,
        clearError: true,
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
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PayslipsStatus.failure,
          errorMessage: 'Failed to load payslips',
        ),
      );
    }
  }

  Future<void> setMonth(int? month) => load(
        month: month,
        clearMonth: month == null,
      );
}
