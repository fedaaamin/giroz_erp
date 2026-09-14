import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/hr/domain/entities/payroll.dart';
import 'package:giroz_erp/features/hr/domain/usecases/hr_usecases.dart';

enum PayrollPeriodsStatus { initial, loading, ready, failure }

class PayrollPeriodsState extends Equatable {
  const PayrollPeriodsState({
    this.status = PayrollPeriodsStatus.initial,
    this.periods = const [],
    this.query = '',
    this.errorMessage,
  });

  final PayrollPeriodsStatus status;
  final List<PayrollPeriod> periods;
  final String query;
  final String? errorMessage;

  bool get isLoading => status == PayrollPeriodsStatus.loading;

  /// Latest among full loaded list (not filtered).
  String? get latestPeriodId {
    if (periods.isEmpty) return null;
    final sorted = [...periods]..sort((a, b) => b.endDate.compareTo(a.endDate));
    return sorted.first.id;
  }

  List<PayrollPeriod> get visible {
    final q = query.trim().toLowerCase();
    final sorted = [...periods]..sort((a, b) => b.endDate.compareTo(a.endDate));
    if (q.isEmpty) return sorted;
    return sorted.where((p) {
      final name = p.name.toLowerCase();
      final cycle = p.cycleType.toLowerCase();
      final start = p.startDate.toIso8601String();
      final end = p.endDate.toIso8601String();
      final gross = p.totalGrossSalary.toString();
      final net = p.totalNetSalary.toString();
      return name.contains(q) ||
          cycle.contains(q) ||
          start.contains(q) ||
          end.contains(q) ||
          gross.contains(q) ||
          net.contains(q);
    }).toList();
  }

  PayrollPeriodsState copyWith({
    PayrollPeriodsStatus? status,
    List<PayrollPeriod>? periods,
    String? query,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PayrollPeriodsState(
      status: status ?? this.status,
      periods: periods ?? this.periods,
      query: query ?? this.query,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, periods, query, errorMessage];
}

class PayrollPeriodsCubit extends Cubit<PayrollPeriodsState> {
  PayrollPeriodsCubit({required GetPayrollPeriods getPayrollPeriods})
      : _getPayrollPeriods = getPayrollPeriods,
        super(const PayrollPeriodsState());

  final GetPayrollPeriods _getPayrollPeriods;

  Future<void> load() async {
    emit(state.copyWith(status: PayrollPeriodsStatus.loading, clearError: true));
    try {
      final periods = await _getPayrollPeriods();
      emit(
        state.copyWith(
          status: PayrollPeriodsStatus.ready,
          periods: periods,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: PayrollPeriodsStatus.failure,
          errorMessage: 'Failed to load payroll',
        ),
      );
    }
  }

  void setQuery(String query) {
    emit(state.copyWith(query: query));
  }
}
