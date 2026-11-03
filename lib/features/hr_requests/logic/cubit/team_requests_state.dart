import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/models/team_pending_count.dart';
import 'package:giroz_erp/features/hr_requests/data/request_mapper.dart';

enum TeamRequestsStatus { initial, loading, ready, failure }

class TeamRequestsState {
  const TeamRequestsState({
    this.status = TeamRequestsStatus.initial,
    this.items = const [],
    this.pendingCount = const TeamPendingCount(),
    this.query = '',
    this.errorMessage,
  });

  final TeamRequestsStatus status;
  final List<EmployeeRequest> items;
  final TeamPendingCount pendingCount;
  final String query;
  final String? errorMessage;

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
    TeamPendingCount? pendingCount,
    String? query,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TeamRequestsState(
      status: status ?? this.status,
      items: items ?? this.items,
      pendingCount: pendingCount ?? this.pendingCount,
      query: query ?? this.query,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
