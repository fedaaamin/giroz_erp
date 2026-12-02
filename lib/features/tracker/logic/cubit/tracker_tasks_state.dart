import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';

class TrackerTasksState extends Equatable {
  const TrackerTasksState({
    this.status = TrackerLoadStatus.initial,
    this.tasks = const [],
    this.journey = const [],
    this.busy = false,
    this.errorMessage,
  });

  final TrackerLoadStatus status;
  final List<AssignedTask> tasks;
  final List<JourneyStop> journey;
  final bool busy;
  final String? errorMessage;

  bool get isLoading => status == TrackerLoadStatus.loading;

  TrackerTasksState copyWith({
    TrackerLoadStatus? status,
    List<AssignedTask>? tasks,
    List<JourneyStop>? journey,
    bool? busy,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TrackerTasksState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      journey: journey ?? this.journey,
      busy: busy ?? this.busy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, tasks, journey, busy, errorMessage];
}
