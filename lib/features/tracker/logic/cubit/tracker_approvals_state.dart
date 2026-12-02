import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';

class TrackerApprovalsState extends Equatable {
  const TrackerApprovalsState({
    this.status = TrackerLoadStatus.initial,
    this.inbox = const [],
    this.decidingId,
    this.errorMessage,
  });

  final TrackerLoadStatus status;
  final List<ApprovalRequest> inbox;

  /// Approval id currently being approved/rejected.
  final String? decidingId;
  final String? errorMessage;

  bool get isLoading => status == TrackerLoadStatus.loading;

  int get pendingCount {
    return inbox.where((item) => item.status == ApprovalStatus.pending).length;
  }

  TrackerApprovalsState copyWith({
    TrackerLoadStatus? status,
    List<ApprovalRequest>? inbox,
    String? decidingId,
    String? errorMessage,
    bool clearDeciding = false,
    bool clearError = false,
  }) {
    return TrackerApprovalsState(
      status: status ?? this.status,
      inbox: inbox ?? this.inbox,
      decidingId: clearDeciding ? null : (decidingId ?? this.decidingId),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, inbox, decidingId, errorMessage];
}
