import 'dart:async';

import 'package:flutter/foundation.dart';

class TaskTimerStopResult {
  const TaskTimerStopResult({
    required this.taskId,
    required this.sessionElapsed,
    required this.totalElapsed,
  });

  final String taskId;
  final Duration sessionElapsed;
  final Duration totalElapsed;
}

/// App-wide task timer so track continues after leaving task details.
class TaskTimerTracker extends ChangeNotifier {
  String? _activeTaskId;
  String _activeTaskTitle = '';
  Duration _baseElapsed = Duration.zero;
  DateTime? _startedAt;
  Timer? _ticker;

  String? get activeTaskId => _activeTaskId;

  String get activeTaskTitle => _activeTaskTitle;

  bool isTracking(String taskId) =>
      _activeTaskId != null && _activeTaskId == taskId;

  bool get hasActiveTimer => _activeTaskId != null;

  Duration get activeElapsed {
    final taskId = _activeTaskId;
    if (taskId == null) return Duration.zero;
    return elapsedFor(taskId);
  }

  String? get activeElapsedLabel {
    final taskId = _activeTaskId;
    if (taskId == null) return null;
    return formatElapsed(elapsedFor(taskId));
  }

  Duration elapsedFor(String taskId) {
    if (!isTracking(taskId)) return Duration.zero;
    final startedAt = _startedAt;
    if (startedAt == null) return _baseElapsed;
    return _baseElapsed + DateTime.now().difference(startedAt);
  }

  String? labelFor(String taskId) {
    if (!isTracking(taskId)) return null;
    return formatElapsed(elapsedFor(taskId));
  }

  static String formatElapsed(Duration elapsed) {
    final hours = elapsed.inHours.toString().padLeft(2, '0');
    final minutes = (elapsed.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  void start({
    required String taskId,
    required Duration baseElapsed,
    String taskTitle = '',
  }) {
    if (taskId.trim().isEmpty) return;
    _ticker?.cancel();
    _activeTaskId = taskId;
    _activeTaskTitle = taskTitle.trim();
    _baseElapsed = baseElapsed;
    _startedAt = DateTime.now();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      notifyListeners();
    });
    notifyListeners();
  }

  /// Stops active timer. Returns session + total, or null if idle.
  TaskTimerStopResult? stop() {
    final taskId = _activeTaskId;
    if (taskId == null) return null;
    final startedAt = _startedAt;
    final sessionElapsed = startedAt == null
        ? Duration.zero
        : DateTime.now().difference(startedAt);
    final totalElapsed = elapsedFor(taskId);
    _ticker?.cancel();
    _ticker = null;
    _activeTaskId = null;
    _activeTaskTitle = '';
    _startedAt = null;
    _baseElapsed = totalElapsed;
    notifyListeners();
    return TaskTimerStopResult(
      taskId: taskId,
      sessionElapsed: sessionElapsed,
      totalElapsed: totalElapsed,
    );
  }

  void applyServerTrackedTime(int trackedTimeSeconds) {
    _baseElapsed = Duration(seconds: trackedTimeSeconds);
    notifyListeners();
  }

  void toggle({
    required String taskId,
    required Duration baseElapsed,
    String taskTitle = '',
  }) {
    if (isTracking(taskId)) {
      stop();
      return;
    }
    start(
      taskId: taskId,
      baseElapsed: baseElapsed,
      taskTitle: taskTitle,
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
