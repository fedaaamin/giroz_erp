import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/data/repos/tracker_repo.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_approvals_state.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';

/// Supervisor approvals inbox.
class TrackerApprovalsCubit extends Cubit<TrackerApprovalsState> {
  TrackerApprovalsCubit({required TrackerRepo repository})
    : _repository = repository,
      super(const TrackerApprovalsState());

  final TrackerRepo _repository;

  Future<void> loadInbox() async {
    emit(state.copyWith(status: TrackerLoadStatus.loading, clearError: true));
    try {
      final inbox = await _repository.approvalInbox();
      if (isClosed) return;
      emit(state.copyWith(status: TrackerLoadStatus.success, inbox: inbox));
    } on TrackerFailure catch (failure) {
      _emitFailure(failure);
    }
  }

  /// Approves or rejects one request. Returns true on success.
  Future<bool> decide({
    required String id,
    required bool approve,
    String? reason,
  }) async {
    emit(state.copyWith(decidingId: id, clearError: true));
    try {
      final decided = await _repository.decideApproval(
        id: id,
        approve: approve,
        reason: reason,
      );
      if (isClosed) return true;
      emit(state.copyWith(inbox: _replaceById(decided), clearDeciding: true));
      return true;
    } on TrackerFailure catch (failure) {
      _emitFailure(failure);
      return false;
    }
  }

  List<ApprovalRequest> _replaceById(ApprovalRequest decided) {
    return [
      for (final item in state.inbox) item.id == decided.id ? decided : item,
    ];
  }

  void _emitFailure(TrackerFailure failure) {
    if (isClosed) return;
    emit(
      state.copyWith(
        status: TrackerLoadStatus.failure,
        errorMessage: failure.message,
        clearDeciding: true,
      ),
    );
  }
}
