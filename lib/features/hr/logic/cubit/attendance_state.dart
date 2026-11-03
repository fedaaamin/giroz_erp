import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/features/hr/data/models/attendance.dart';

class AttendanceState extends Equatable {
  const AttendanceState({
    this.status = ListStatus.initial,
    this.items = const [],
    this.visibleItems = const [],
    this.employeeQuery = '',
    this.department,
    this.fromDate,
    this.toDate,
    this.errorMessage,
    this.pageNumber = 1,
    this.hasNextPage = false,
    this.loadingMore = false,
  });

  final ListStatus status;
  final List<Attendance> items;
  final List<Attendance> visibleItems;
  final String employeeQuery;
  final String? department;
  final DateTime? fromDate;
  final DateTime? toDate;
  final String? errorMessage;
  final int pageNumber;
  final bool hasNextPage;
  final bool loadingMore;

  bool get isLoading => status == ListStatus.loading;
  bool get hasError => status == ListStatus.failure;
  bool get filtersActive =>
      employeeQuery.trim().isNotEmpty ||
      department != null ||
      fromDate != null ||
      toDate != null;

  AttendanceState copyWith({
    ListStatus? status,
    List<Attendance>? items,
    List<Attendance>? visibleItems,
    String? employeeQuery,
    String? department,
    bool clearDepartment = false,
    DateTime? fromDate,
    bool clearFromDate = false,
    DateTime? toDate,
    bool clearToDate = false,
    String? errorMessage,
    bool clearError = false,
    int? pageNumber,
    bool? hasNextPage,
    bool? loadingMore,
  }) {
    return AttendanceState(
      status: status ?? this.status,
      items: items ?? this.items,
      visibleItems: visibleItems ?? this.visibleItems,
      employeeQuery: employeeQuery ?? this.employeeQuery,
      department: clearDepartment ? null : (department ?? this.department),
      fromDate: clearFromDate ? null : (fromDate ?? this.fromDate),
      toDate: clearToDate ? null : (toDate ?? this.toDate),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      pageNumber: pageNumber ?? this.pageNumber,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      loadingMore: loadingMore ?? this.loadingMore,
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        visibleItems,
        employeeQuery,
        department,
        fromDate,
        toDate,
        errorMessage,
        pageNumber,
        hasNextPage,
        loadingMore,
      ];
}
