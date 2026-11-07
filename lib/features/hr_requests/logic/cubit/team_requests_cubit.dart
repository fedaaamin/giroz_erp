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

  Future<void> load() async {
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
          pageNumber: page.pageNumber,
          hasNextPage: page.hasNextPage,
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

  Future<void> loadMore() async {
    if (isClosed) return;
    if (state.loadingMore || !state.hasNextPage || state.isLoading) return;

    emit(state.copyWith(loadingMore: true, clearError: true));
    try {
      final nextPage = state.pageNumber + 1;
      final page = await _repository.getTeamRequests(
        pageNumber: nextPage,
        pageSize: _pageSize,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TeamRequestsStatus.ready,
          items: [...state.items, ...page.items],
          pageNumber: page.pageNumber,
          hasNextPage: page.hasNextPage,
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

  void setQuery(String query) {
    emit(state.copyWith(query: query));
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
