import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/models/request_type_info.dart';
import 'package:giroz_erp/features/hr_requests/data/models/requests_filter_lookups.dart';

enum MyRequestsStatus { initial, loading, ready, failure }

class MyRequestsState extends Equatable {
  const MyRequestsState({
    this.status = MyRequestsStatus.initial,
    this.apiItems = const [],
    this.requestTypes = const [],
    this.lookups = const RequestsFilterLookups(),
    this.lookupsLoading = false,
    this.lookupsLoaded = false,
    this.query = '',
    this.filtersOpen = false,
    this.fromDate,
    this.filterStatusId,
    this.filterRequestTypeId,
    this.pageNumber = 1,
    this.hasNextPage = false,
    this.loadingMore = false,
    this.errorMessage,
  });

  final MyRequestsStatus status;
  final List<EmployeeRequest> apiItems;
  final List<RequestTypeInfo> requestTypes;
  final RequestsFilterLookups lookups;
  final bool lookupsLoading;
  final bool lookupsLoaded;
  final String query;
  final bool filtersOpen;
  final DateTime? fromDate;
  final int? filterStatusId;
  final int? filterRequestTypeId;
  final int pageNumber;
  final bool hasNextPage;
  final bool loadingMore;
  final String? errorMessage;

  bool get isLoading => status == MyRequestsStatus.loading;
  bool get hasError => status == MyRequestsStatus.failure;
  bool get filtersActive =>
      fromDate != null ||
      filterStatusId != null ||
      filterRequestTypeId != null;

  List<EmployeeRequest> get visible {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return apiItems;
    return apiItems.where((r) {
      final type = (r.requestTypeName ?? '').toLowerCase();
      final id = '${r.id ?? ''}';
      final details = (r.requestDetails ?? '').toLowerCase();
      final st = (r.statusName ?? '').toLowerCase();
      return type.contains(q) ||
          id.contains(q) ||
          details.contains(q) ||
          st.contains(q);
    }).toList();
  }

  EmployeeRequest? byId(String id) {
    final n = int.tryParse(id);
    for (final e in apiItems) {
      if (e.id != null && (e.id.toString() == id || e.id == n)) return e;
    }
    return null;
  }

  MyRequestsState copyWith({
    MyRequestsStatus? status,
    List<EmployeeRequest>? apiItems,
    List<RequestTypeInfo>? requestTypes,
    RequestsFilterLookups? lookups,
    bool? lookupsLoading,
    bool? lookupsLoaded,
    String? query,
    bool? filtersOpen,
    DateTime? fromDate,
    int? filterStatusId,
    int? filterRequestTypeId,
    int? pageNumber,
    bool? hasNextPage,
    bool? loadingMore,
    String? errorMessage,
    bool clearError = false,
    bool clearFromDate = false,
    bool clearStatus = false,
    bool clearRequestType = false,
  }) {
    return MyRequestsState(
      status: status ?? this.status,
      apiItems: apiItems ?? this.apiItems,
      requestTypes: requestTypes ?? this.requestTypes,
      lookups: lookups ?? this.lookups,
      lookupsLoading: lookupsLoading ?? this.lookupsLoading,
      lookupsLoaded: lookupsLoaded ?? this.lookupsLoaded,
      query: query ?? this.query,
      filtersOpen: filtersOpen ?? this.filtersOpen,
      fromDate: clearFromDate ? null : (fromDate ?? this.fromDate),
      filterStatusId:
          clearStatus ? null : (filterStatusId ?? this.filterStatusId),
      filterRequestTypeId: clearRequestType
          ? null
          : (filterRequestTypeId ?? this.filterRequestTypeId),
      pageNumber: pageNumber ?? this.pageNumber,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      loadingMore: loadingMore ?? this.loadingMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        apiItems,
        requestTypes,
        lookups,
        lookupsLoading,
        lookupsLoaded,
        query,
        filtersOpen,
        fromDate,
        filterStatusId,
        filterRequestTypeId,
        pageNumber,
        hasNextPage,
        loadingMore,
        errorMessage,
      ];
}
