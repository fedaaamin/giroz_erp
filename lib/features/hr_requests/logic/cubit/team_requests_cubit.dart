import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/models/request_reject_reason.dart';
import 'package:giroz_erp/features/hr_requests/data/models/request_type_info.dart';
import 'package:giroz_erp/features/hr_requests/data/repos/hr_requests_repository.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_state.dart';

class TeamRequestsCubit extends Cubit<TeamRequestsState> {
  TeamRequestsCubit({required HrRequestsRepository repository})
      : _repository = repository,
        super(const TeamRequestsState());

  final HrRequestsRepository _repository;

  static const _pageSize = 20;

  Future<void> load({
    String? employeeId,
    int? requestTypeId,
    int? statusId,
    bool useStateFilters = true,
  }) async {
    final resolvedEmployeeId =
        useStateFilters ? state.employeeId : employeeId;
    final resolvedRequestTypeId =
        useStateFilters ? state.requestTypeId : requestTypeId;
    final resolvedStatusId = useStateFilters ? state.statusId : statusId;

    emit(
      state.copyWith(
        status: TeamRequestsStatus.loading,
        pageNumber: 1,
        hasNextPage: false,
        loadingMore: false,
        clearError: true,
      ),
    );
    try {
      final pageFuture = _repository.getTeamRequests(
        pageNumber: 1,
        pageSize: _pageSize,
        employeeId: resolvedEmployeeId,
        requestType: resolvedRequestTypeId,
        status: resolvedStatusId,
      );
      final countsFuture = _repository.getTeamPendingCount();
      final PagedEmployeeRequests page = await pageFuture;
      final counts = await countsFuture;
      final types = await _loadRequestTypesSafe();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TeamRequestsStatus.ready,
          items: page.items,
          requestTypes: types,
          pendingCount: counts,
          pageNumber: 1,
          hasNextPage: _hasMore(page),
          loadingMore: false,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TeamRequestsStatus.failure,
          loadingMore: false,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TeamRequestsStatus.failure,
          loadingMore: false,
          errorMessage: 'Failed to load team requests',
        ),
      );
    }
  }

  Future<void> loadFilterLookups({bool force = false}) async {
    if (isClosed) return;
    if (!force && (state.lookupsLoaded || state.lookupsLoading)) return;
    emit(state.copyWith(lookupsLoading: true));
    try {
      final lookups = await _repository.getFilterLookups();
      if (isClosed) return;
      emit(
        state.copyWith(
          lookups: lookups,
          lookupsLoading: false,
          lookupsLoaded: true,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(lookupsLoading: false));
    }
  }

  Future<void> loadMore() async {
    if (isClosed) return;
    if (state.loadingMore || !state.hasNextPage || state.isLoading) return;

    final nextPage = state.pageNumber + 1;
    emit(state.copyWith(loadingMore: true, clearError: true));
    try {
      final page = await _repository.getTeamRequests(
        pageNumber: nextPage,
        pageSize: _pageSize,
        employeeId: state.employeeId,
        requestType: state.requestTypeId,
        status: state.statusId,
      );
      if (isClosed) return;
      if (page.items.isEmpty) {
        emit(
          state.copyWith(
            hasNextPage: false,
            loadingMore: false,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          status: TeamRequestsStatus.ready,
          items: [...state.items, ...page.items],
          pageNumber: nextPage,
          hasNextPage: _hasMore(page),
          loadingMore: false,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          loadingMore: false,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          loadingMore: false,
          errorMessage: 'Failed to load more team requests',
        ),
      );
    }
  }

  bool _hasMore(PagedEmployeeRequests page) {
    if (page.items.isEmpty) return false;
    return page.hasNextPage ||
        (page.totalPages > 0 && page.pageNumber < page.totalPages) ||
        page.items.length >= _pageSize;
  }

  Future<void> applyFilters({
    String? employeeId,
    int? requestTypeId,
    int? statusId,
  }) async {
    emit(
      state.copyWith(
        employeeId: employeeId,
        clearEmployeeId: employeeId == null,
        requestTypeId: requestTypeId,
        clearRequestTypeId: requestTypeId == null,
        statusId: statusId,
        clearStatusId: statusId == null,
      ),
    );
    await load(
      employeeId: employeeId,
      requestTypeId: requestTypeId,
      statusId: statusId,
      useStateFilters: false,
    );
  }

  Future<void> resetFilters() async {
    emit(
      state.copyWith(
        clearEmployeeId: true,
        clearRequestTypeId: true,
        clearStatusId: true,
      ),
    );
    await load(
      employeeId: null,
      requestTypeId: null,
      statusId: null,
      useStateFilters: false,
    );
  }

  Future<List<RequestRejectReason>> fetchRejectReasons() async {
    return _repository.getRejectReasons();
  }

  Future<bool> approveRequest(int id, {String notes = ''}) async {
    if (isClosed || state.actionLoading) return false;
    emit(state.copyWith(actionLoading: true, clearError: true));
    try {
      await _repository.approveRequest(id, notes: notes);
      if (isClosed) return false;
      emit(state.copyWith(actionLoading: false));
      await load();
      return true;
    } on ApiException catch (error) {
      if (isClosed) return false;
      emit(
        state.copyWith(
          actionLoading: false,
          errorMessage: error.message,
        ),
      );
      return false;
    } catch (_) {
      if (isClosed) return false;
      emit(
        state.copyWith(
          actionLoading: false,
          errorMessage: 'Failed to approve request',
        ),
      );
      return false;
    }
  }

  Future<bool> rejectRequest(
    int id, {
    required int rejectReasonId,
    String rejectReasonNotes = '',
  }) async {
    if (isClosed || state.actionLoading) return false;
    emit(state.copyWith(actionLoading: true, clearError: true));
    try {
      await _repository.rejectRequest(
        id,
        rejectReasonId: rejectReasonId,
        rejectReasonNotes: rejectReasonNotes,
      );
      if (isClosed) return false;
      emit(state.copyWith(actionLoading: false));
      await load();
      return true;
    } on ApiException catch (error) {
      if (isClosed) return false;
      emit(
        state.copyWith(
          actionLoading: false,
          errorMessage: error.message,
        ),
      );
      return false;
    } catch (_) {
      if (isClosed) return false;
      emit(
        state.copyWith(
          actionLoading: false,
          errorMessage: 'Failed to reject request',
        ),
      );
      return false;
    }
  }

  Future<List<RequestTypeInfo>> _loadRequestTypesSafe() async {
    try {
      return await _repository.getRequestTypes();
    } catch (_) {
      return state.requestTypes;
    }
  }
}
