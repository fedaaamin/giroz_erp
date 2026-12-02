import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/data/repos/tracker_repo.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_team_tasks_state.dart';

/// Supervisor view: tasks of every salesman in the team.
class TrackerTeamTasksCubit extends Cubit<TrackerTeamTasksState> {
  TrackerTeamTasksCubit({required TrackerRepo repository})
    : _repository = repository,
      super(const TrackerTeamTasksState());

  final TrackerRepo _repository;

  Future<void> load() async {
    emit(const TrackerTeamTasksState(status: TrackerLoadStatus.loading));
    try {
      final kpis = await _repository.teamKpis();
      final tasks = await _loadTasksOf(kpis.reps);
      if (isClosed) return;
      emit(
        TrackerTeamTasksState(
          status: TrackerLoadStatus.success,
          reps: kpis.reps,
          tasks: tasks,
        ),
      );
    } on TrackerFailure catch (failure) {
      if (isClosed) return;
      emit(
        TrackerTeamTasksState(
          status: TrackerLoadStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  Future<List<AssignedTask>> _loadTasksOf(List<RepDayStats> reps) async {
    final tasks = <AssignedTask>[];
    for (final rep in reps) {
      tasks.addAll(await _repository.assignedTasks(rep.userId));
    }
    return tasks;
  }
}
