import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/features/hr/data/models/employee.dart';
import 'package:giroz_erp/features/hr/data/models/employee_filter_lookups.dart';

class EmployeesState extends Equatable {
  const EmployeesState({
    this.status = ListStatus.initial,
    this.items = const [],
    this.visibleItems = const [],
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
  final List<Employee> visibleItems;
  final String query;
  final int? departmentId;
  final int? positionId;
  final EmployeeFilterLookups lookups;
  final bool lookupsLoading;
  final bool lookupsLoaded;
  final String? errorMessage;

  bool get isLoading => status == ListStatus.loading;
  bool get hasError => status == ListStatus.failure;

  EmployeesState copyWith({
    ListStatus? status,
    List<Employee>? items,
    List<Employee>? visibleItems,
    String? query,
    int? departmentId,
    bool clearDepartmentId = false,
    int? positionId,
    bool clearPositionId = false,
    EmployeeFilterLookups? lookups,
    bool? lookupsLoading,
    bool? lookupsLoaded,
    String? errorMessage,
    bool clearError = false,
  }) {
    return EmployeesState(
      status: status ?? this.status,
      items: items ?? this.items,
      visibleItems: visibleItems ?? this.visibleItems,
      query: query ?? this.query,
      departmentId:
          clearDepartmentId ? null : (departmentId ?? this.departmentId),
      positionId: clearPositionId ? null : (positionId ?? this.positionId),
      lookups: lookups ?? this.lookups,
      lookupsLoading: lookupsLoading ?? this.lookupsLoading,
      lookupsLoaded: lookupsLoaded ?? this.lookupsLoaded,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        visibleItems,
        query,
        departmentId,
        positionId,
        lookups,
        lookupsLoading,
        lookupsLoaded,
        errorMessage,
      ];
}
