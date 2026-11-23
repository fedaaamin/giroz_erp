import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/features/hr/data/models/payroll/payroll.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_payroll_repository.dart';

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
    Optional<String>? errorMessage,
  }) {
    return PayrollPeriodsState(
      status: status ?? this.status,
      periods: periods ?? this.periods,
      query: query ?? this.query,
      errorMessage: errorMessage != null
          ? errorMessage.value
          : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, periods, query, errorMessage];
}

class PayrollPeriodsCubit extends Cubit<PayrollPeriodsState> {
  PayrollPeriodsCubit({required HrPayrollRepository repository})
    : _repository = repository,
      super(const PayrollPeriodsState());

  final HrPayrollRepository _repository;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: PayrollPeriodsStatus.loading,
        errorMessage: const Optional(null),
      ),
    );
    try {
      final periods = await _repository.getPayrollPeriods();
      emit(
        state.copyWith(status: PayrollPeriodsStatus.ready, periods: periods),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: PayrollPeriodsStatus.failure,
          errorMessage: const Optional('Failed to load payroll'),
        ),
      );
    }
  }

  void setQuery(String query) {
    emit(state.copyWith(query: query));
  }
}
