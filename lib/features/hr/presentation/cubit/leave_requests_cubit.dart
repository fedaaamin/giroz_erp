import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/features/hr/domain/entities/leave_request.dart';
import 'package:giroz_erp/features/hr/domain/usecases/hr_usecases.dart';

class LeaveRequestsCubit extends Cubit<ListViewState<LeaveRequest>> {
  LeaveRequestsCubit({
    required GetLeaveRequests getLeaveRequests,
    required AddLeaveRequest addLeaveRequest,
    required UpdateLeaveRequest updateLeaveRequest,
  })  : _getLeaveRequests = getLeaveRequests,
        _addLeaveRequest = addLeaveRequest,
        _updateLeaveRequest = updateLeaveRequest,
        super(const ListViewState<LeaveRequest>());

  final GetLeaveRequests _getLeaveRequests;
  final AddLeaveRequest _addLeaveRequest;
  final UpdateLeaveRequest _updateLeaveRequest;

  static const statuses = ['Pending', 'Approved', 'Rejected'];

  Future<void> load() async {
    emit(state.copyWith(status: ListStatus.loading, clearError: true));
    try {
      final items = await _getLeaveRequests();
      emit(
        state.copyWith(
          status: ListStatus.success,
          items: items,
          visibleItems: _applyFilters(items, state.query, state.statusFilter),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ListStatus.failure,
          errorMessage: 'Failed to load leave requests',
        ),
      );
    }
  }

  void search(String query) {
    emit(
      state.copyWith(
        query: query,
        visibleItems: _applyFilters(state.items, query, state.statusFilter),
      ),
    );
  }

  void filterByStatus(String? status) {
    emit(
      state.copyWith(
        statusFilter: status,
        clearStatusFilter: status == null,
        visibleItems: _applyFilters(state.items, state.query, status),
      ),
    );
  }

  Future<void> add(LeaveRequest request) async {
    final created = await _addLeaveRequest(request);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
      ),
    );
  }

  Future<void> update(LeaveRequest request) async {
    final updated = await _updateLeaveRequest(request);
    final items = state.items
        .map((e) => e.id == updated.id ? updated : e)
        .toList(growable: false);
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(items, state.query, state.statusFilter),
      ),
    );
  }

  List<LeaveRequest> _applyFilters(
    List<LeaveRequest> source,
    String query,
    String? status,
  ) {
    final q = query.trim().toLowerCase();
    return source.where((item) {
      final matchesStatus = status == null || item.status == status;
      final matchesQuery = q.isEmpty ||
          item.employeeName.toLowerCase().contains(q) ||
          item.type.toLowerCase().contains(q) ||
          item.status.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList(growable: false);
  }
}
