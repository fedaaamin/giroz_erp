import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/models/request_type_info.dart';
import 'package:giroz_erp/features/hr_requests/data/models/requests_filter_lookups.dart';
import 'package:giroz_erp/features/hr_requests/data/models/team_pending_count.dart';

enum TeamRequestsStatus { initial, loading, ready, failure }

class TeamRequestsState {
  const TeamRequestsState({
    this.status = TeamRequestsStatus.initial,
    this.items = const [],
    this.requestTypes = const [],
    this.pendingCount = const TeamPendingCount(),
    this.lookups = const RequestsFilterLookups(),
    this.lookupsLoading = false,
    this.lookupsLoaded = false,
    this.employeeId,
    this.requestTypeId,
    this.statusId,
    this.pageNumber = 1,
    this.hasNextPage = false,
    this.loadingMore = false,
    this.actionLoading = false,
    this.errorMessage,
  });

  final TeamRequestsStatus status;
  final List<EmployeeRequest> items;
  final List<RequestTypeInfo> requestTypes;
  final TeamPendingCount pendingCount;
  final RequestsFilterLookups lookups;
  final bool lookupsLoading;
  final bool lookupsLoaded;
  final String? employeeId;
  final int? requestTypeId;
  final int? statusId;
  final int pageNumber;
  final bool hasNextPage;
  final bool loadingMore;
  final bool actionLoading;
  final String? errorMessage;

  bool get isLoading => status == TeamRequestsStatus.loading;

  bool get hasActiveFilters =>
      employeeId != null || requestTypeId != null || statusId != null;

  List<EmployeeRequest> get visibleItems => items;

  TeamRequestsState copyWith({
    TeamRequestsStatus? status,
    List<EmployeeRequest>? items,
    List<RequestTypeInfo>? requestTypes,
    TeamPendingCount? pendingCount,
    RequestsFilterLookups? lookups,
    bool? lookupsLoading,
    bool? lookupsLoaded,
    String? employeeId,
    bool clearEmployeeId = false,
    int? requestTypeId,
    bool clearRequestTypeId = false,
    int? statusId,
    bool clearStatusId = false,
    int? pageNumber,
    bool? hasNextPage,
    bool? loadingMore,
    bool? actionLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TeamRequestsState(
      status: status ?? this.status,
      items: items ?? this.items,
      requestTypes: requestTypes ?? this.requestTypes,
      pendingCount: pendingCount ?? this.pendingCount,
      lookups: lookups ?? this.lookups,
      lookupsLoading: lookupsLoading ?? this.lookupsLoading,
      lookupsLoaded: lookupsLoaded ?? this.lookupsLoaded,
      employeeId: clearEmployeeId ? null : (employeeId ?? this.employeeId),
      requestTypeId:
          clearRequestTypeId ? null : (requestTypeId ?? this.requestTypeId),
      statusId: clearStatusId ? null : (statusId ?? this.statusId),
      pageNumber: pageNumber ?? this.pageNumber,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      loadingMore: loadingMore ?? this.loadingMore,
      actionLoading: actionLoading ?? this.actionLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
