import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';

class EmployeesState extends Equatable {
  const EmployeesState({
    this.status = ListStatus.initial,
    this.items = const [],
    this.visibleItems = const [],
    this.query = '',
    this.departmentChip,
    this.filterDepartment,
    this.filterPosition,
    this.contractType,
    this.showTerminated = false,
    this.errorMessage,
  });

  final ListStatus status;
  final List<Employee> items;
  final List<Employee> visibleItems;
  final String query;
  final String? departmentChip;
  final String? filterDepartment;
  final String? filterPosition;
  final String? contractType;
  final bool showTerminated;
  final String? errorMessage;

  bool get isLoading => status == ListStatus.loading;
  bool get hasError => status == ListStatus.failure;

  EmployeesState copyWith({
    ListStatus? status,
    List<Employee>? items,
    List<Employee>? visibleItems,
    String? query,
    String? departmentChip,
    bool clearDepartmentChip = false,
    String? filterDepartment,
    bool clearFilterDepartment = false,
    String? filterPosition,
    bool clearFilterPosition = false,
    String? contractType,
    bool clearContractType = false,
    bool? showTerminated,
    String? errorMessage,
    bool clearError = false,
  }) {
    return EmployeesState(
      status: status ?? this.status,
      items: items ?? this.items,
      visibleItems: visibleItems ?? this.visibleItems,
      query: query ?? this.query,
      departmentChip: clearDepartmentChip
          ? null
          : (departmentChip ?? this.departmentChip),
      filterDepartment: clearFilterDepartment
          ? null
          : (filterDepartment ?? this.filterDepartment),
      filterPosition: clearFilterPosition
          ? null
          : (filterPosition ?? this.filterPosition),
      contractType:
          clearContractType ? null : (contractType ?? this.contractType),
      showTerminated: showTerminated ?? this.showTerminated,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        visibleItems,
        query,
        departmentChip,
        filterDepartment,
        filterPosition,
        contractType,
        showTerminated,
        errorMessage,
      ];
}
