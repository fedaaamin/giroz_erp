import 'package:giroz_erp/core/networking/json_fields.dart';

/// PATCH `/api/tasks/{id}/tracked-time` response `Data`.
class TaskTrackedTimeResult {
  const TaskTrackedTimeResult({required this.trackedTime});

  /// Total tracked time in seconds.
  final int trackedTime;

  factory TaskTrackedTimeResult.fromJson(Map<String, dynamic> json) {
    return TaskTrackedTimeResult(
      trackedTime: jsonInt(json['TrackedTime']),
    );
  }
}
