import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/features/hr/data/models/employee/employee.dart';
import 'package:giroz_erp/features/hr/data/models/employee/employee_filter_lookups.dart';

class EmployeesState extends Equatable {
  const EmployeesState({
    this.status = ListStatus.initial,
    this.items = const [],
    this.query = '',
    this.departmentId,
    this.positionId,
    this.lookups = const EmployeeFilterLookups(),
    this.lookupsLoading = false,
    this.lookupsLoaded = false,
    this.errorMessage,
  });

  final ListStatus status;
  final List<Employee> items;
  final String query;
  final int? departmentId;
  final int? positionId;
  final EmployeeFilterLookups lookups;
  final bool lookupsLoading;
  final bool lookupsLoaded;
  final String? errorMessage;

  /// Same as [items] (API already filtered). Kept for call-site clarity.
  List<Employee> get visibleItems => items;

  bool get isLoading => status == ListStatus.loading;
  bool get hasError => status == ListStatus.failure;

  EmployeesState copyWith({
    ListStatus? status,
    List<Employee>? items,
    String? query,
    Optional<int>? departmentId,
    Optional<int>? positionId,
    EmployeeFilterLookups? lookups,
    bool? lookupsLoading,
    bool? lookupsLoaded,
    Optional<String>? errorMessage,
  }) {
    return EmployeesState(
      status: status ?? this.status,
      items: items ?? this.items,
      query: query ?? this.query,
      departmentId:
          departmentId != null ? departmentId.value : this.departmentId,
      positionId: positionId != null ? positionId.value : this.positionId,
      lookups: lookups ?? this.lookups,
      lookupsLoading: lookupsLoading ?? this.lookupsLoading,
      lookupsLoaded: lookupsLoaded ?? this.lookupsLoaded,
      errorMessage:
          errorMessage != null ? errorMessage.value : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        query,
        departmentId,
        positionId,
        lookups,
        lookupsLoading,
        lookupsLoaded,
        errorMessage,
      ];
}
