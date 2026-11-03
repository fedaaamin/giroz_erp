import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/repos/hr_requests_repository.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_state.dart';

class TeamRequestsCubit extends Cubit<TeamRequestsState> {
  TeamRequestsCubit({required HrRequestsRepository repository})
      : _repository = repository,
        super(const TeamRequestsState());

  final HrRequestsRepository _repository;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: TeamRequestsStatus.loading,
        clearError: true,
      ),
    );
    try {
      final pageFuture = _repository.getTeamRequests(
        pageNumber: 1,
        pageSize: 100,
      );
      final countsFuture = _repository.getTeamPendingCount();
      final PagedEmployeeRequests page = await pageFuture;
      final counts = await countsFuture;
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TeamRequestsStatus.ready,
          items: page.items,
          pendingCount: counts,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TeamRequestsStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TeamRequestsStatus.failure,
          errorMessage: 'Failed to load team requests',
        ),
      );
    }
  }

  void setQuery(String query) {
    emit(state.copyWith(query: query));
  }

  void archiveLocal(int? id) {
    if (id == null) return;
    emit(
      state.copyWith(
        items: state.items.where((e) => e.id != id).toList(growable: false),
      ),
    );
  }
}
