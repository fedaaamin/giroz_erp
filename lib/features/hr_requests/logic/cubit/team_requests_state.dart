import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/models/request_type_info.dart';
import 'package:giroz_erp/features/hr_requests/data/models/team_pending_count.dart';
import 'package:giroz_erp/features/hr_requests/data/request_mapper.dart';

enum TeamRequestsStatus { initial, loading, ready, failure }

class TeamRequestsState {
  const TeamRequestsState({
    this.status = TeamRequestsStatus.initial,
    this.items = const [],
    this.requestTypes = const [],
    this.pendingCount = const TeamPendingCount(),
    this.query = '',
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
  final String query;
  final int pageNumber;
  final bool hasNextPage;
  final bool loadingMore;
  final bool actionLoading;
  final String? errorMessage;

  bool get isLoading => status == TeamRequestsStatus.loading;

  List<EmployeeRequest> get visibleItems {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((item) {
      final card = RequestMapper.toCard(m: item);
      return card.employeeName.toLowerCase().contains(q) ||
          card.department.toLowerCase().contains(q) ||
          card.type.toLowerCase().contains(q) ||
          card.code.toLowerCase().contains(q) ||
          card.description.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  TeamRequestsState copyWith({
    TeamRequestsStatus? status,
    List<EmployeeRequest>? items,
    List<RequestTypeInfo>? requestTypes,
    TeamPendingCount? pendingCount,
    String? query,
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
      query: query ?? this.query,
      pageNumber: pageNumber ?? this.pageNumber,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      loadingMore: loadingMore ?? this.loadingMore,
      actionLoading: actionLoading ?? this.actionLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
