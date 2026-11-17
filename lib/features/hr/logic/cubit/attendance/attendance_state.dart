import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance_filter_lookups.dart';

class AttendanceState extends Equatable {
  const AttendanceState({
    this.status = ListStatus.initial,
    this.items = const [],
    this.lookups = const AttendanceFilterLookups(),
    this.lookupsLoading = false,
    this.departmentId,
    this.employeeId,
    this.fromDate,
    this.toDate,
    this.errorMessage,
    this.pageNumber = 1,
    this.hasNextPage = false,
    this.loadingMore = false,
  });

  final ListStatus status;
  final List<Attendance> items;
  final AttendanceFilterLookups lookups;
  final bool lookupsLoading;
  final int? departmentId;
  final String? employeeId;
  final DateTime? fromDate;
  final DateTime? toDate;
  final String? errorMessage;
  final int pageNumber;
  final bool hasNextPage;
  final bool loadingMore;

  /// Same as [items] (paging already filtered). Kept for call-site clarity.
  List<Attendance> get visibleItems => items;

  bool get isLoading => status == ListStatus.loading;
  bool get hasError => status == ListStatus.failure;
  bool get filtersActive =>
      departmentId != null ||
      (employeeId != null && employeeId!.trim().isNotEmpty) ||
      fromDate != null ||
      toDate != null;

  AttendanceState copyWith({
    ListStatus? status,
    List<Attendance>? items,
    AttendanceFilterLookups? lookups,
    bool? lookupsLoading,
    Optional<int>? departmentId,
    Optional<String>? employeeId,
    Optional<DateTime>? fromDate,
    Optional<DateTime>? toDate,
    Optional<String>? errorMessage,
    int? pageNumber,
    bool? hasNextPage,
    bool? loadingMore,
  }) {
    return AttendanceState(
      status: status ?? this.status,
      items: items ?? this.items,
      lookups: lookups ?? this.lookups,
      lookupsLoading: lookupsLoading ?? this.lookupsLoading,
      departmentId:
          departmentId != null ? departmentId.value : this.departmentId,
      employeeId: employeeId != null ? employeeId.value : this.employeeId,
      fromDate: fromDate != null ? fromDate.value : this.fromDate,
      toDate: toDate != null ? toDate.value : this.toDate,
      errorMessage:
          errorMessage != null ? errorMessage.value : this.errorMessage,
      pageNumber: pageNumber ?? this.pageNumber,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      loadingMore: loadingMore ?? this.loadingMore,
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        lookups,
        lookupsLoading,
        departmentId,
        employeeId,
        fromDate,
        toDate,
        errorMessage,
        pageNumber,
        hasNextPage,
        loadingMore,
      ];
}
