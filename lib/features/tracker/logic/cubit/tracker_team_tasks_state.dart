import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';

class TrackerTeamTasksState extends Equatable {
  const TrackerTeamTasksState({
    this.status = TrackerLoadStatus.initial,
    this.reps = const [],
    this.tasks = const [],
    this.errorMessage,
  });

  final TrackerLoadStatus status;
  final List<RepDayStats> reps;
  final List<AssignedTask> tasks;
  final String? errorMessage;

  bool get isLoading => status == TrackerLoadStatus.loading;

  List<AssignedTask> tasksOf(String userId) {
    return tasks.where((task) => task.userId == userId).toList();
  }

  /// Tasks whose owner is not in the current team list.
  List<AssignedTask> get unassignedOwnerTasks {
    final repIds = reps.map((rep) => rep.userId).toSet();
    return tasks.where((task) => !repIds.contains(task.userId)).toList();
  }

  @override
  List<Object?> get props => [status, reps, tasks, errorMessage];
}
