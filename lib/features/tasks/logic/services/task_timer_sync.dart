import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_list_repository.dart';
import 'package:giroz_erp/features/tasks/logic/services/task_timer_tracker.dart';

class TaskTimerSyncResult {
  const TaskTimerSyncResult({
    required this.taskId,
    required this.totalElapsed,
    this.serverTrackedTime,
    this.errorMessage,
  });

  final String taskId;
  final Duration totalElapsed;
  final int? serverTrackedTime;
  final String? errorMessage;
}

/// Stop local timer and PATCH session seconds to API.
Future<TaskTimerSyncResult?> stopTaskTimerAndSync() async {
  final tracker = sl<TaskTimerTracker>();
  final stopped = tracker.stop();
  if (stopped == null) return null;

  final numericId = int.tryParse(stopped.taskId);
  final sessionSeconds = stopped.sessionElapsed.inSeconds;
  if (numericId == null || sessionSeconds <= 0) {
    return TaskTimerSyncResult(
      taskId: stopped.taskId,
      totalElapsed: stopped.totalElapsed,
    );
  }

  try {
    final trackedTime = await sl<TasksListRepository>().updateTrackedTime(
      taskId: numericId,
      timeSeconds: sessionSeconds,
    );
    tracker.applyServerTrackedTime(trackedTime);
    return TaskTimerSyncResult(
      taskId: stopped.taskId,
      totalElapsed: Duration(seconds: trackedTime),
      serverTrackedTime: trackedTime,
    );
  } on ApiException catch (error) {
    return TaskTimerSyncResult(
      taskId: stopped.taskId,
      totalElapsed: stopped.totalElapsed,
      errorMessage: error.message,
    );
  } catch (_) {
    return TaskTimerSyncResult(
      taskId: stopped.taskId,
      totalElapsed: stopped.totalElapsed,
      errorMessage: 'Failed to update tracked time',
    );
  }
}
