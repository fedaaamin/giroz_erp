import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_by_user.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_item.dart';

List<TaskStatusDataItem> projectHomeByUsersStatusKeys(
  List<TaskStatusDataByUser> users,
) {
  final seen = <int>{};
  final keys = <TaskStatusDataItem>[];
  for (final user in users) {
    for (final status in user.statuses) {
      if (seen.add(status.statusId)) {
        keys.add(
          TaskStatusDataItem(
            statusId: status.statusId,
            statusName: status.statusName,
            statusBgColor: status.statusBgColor,
            statusFontColor: status.statusFontColor,
          ),
        );
      }
    }
  }
  return keys;
}

int projectHomeByUsersMaxStack(List<TaskStatusDataByUser> users) {
  var max = 0;
  for (final user in users) {
    final total = user.statuses.fold<int>(0, (sum, item) => sum + item.count);
    if (total > max) max = total;
  }
  return max;
}

int projectHomeUserStatusCount(TaskStatusDataByUser user, int statusId) {
  for (final status in user.statuses) {
    if (status.statusId == statusId) return status.count;
  }
  return 0;
}
