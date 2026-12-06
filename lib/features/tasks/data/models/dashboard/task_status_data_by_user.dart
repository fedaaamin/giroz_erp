import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_item.dart';

/// One row from `POST /api/tasks/dashboard/status-data-by-users` Data array.
class TaskStatusDataByUser {
  const TaskStatusDataByUser({
    required this.userId,
    required this.userName,
    this.statuses = const [],
  });

  final String userId;
  final String userName;
  final List<TaskStatusDataItem> statuses;

  factory TaskStatusDataByUser.fromJson(Map<String, dynamic> json) {
    final raw = json['Statuses'];
    final statuses = <TaskStatusDataItem>[];
    if (raw is List) {
      for (final entry in raw) {
        if (entry is Map) {
          statuses.add(
            TaskStatusDataItem.fromJson(Map<String, dynamic>.from(entry)),
          );
        }
      }
    }

    return TaskStatusDataByUser(
      userId: '${json['UserId'] ?? ''}'.trim(),
      userName: '${json['UserName'] ?? ''}'.trim(),
      statuses: List.unmodifiable(statuses),
    );
  }
}
