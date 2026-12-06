/// One row from `POST /api/tasks/dashboard/status-data` Data array.
class TaskStatusDataItem {
  const TaskStatusDataItem({
    required this.statusId,
    required this.statusName,
    this.statusBgColor = '',
    this.statusFontColor = '',
    this.count = 0,
  });

  final int statusId;
  final String statusName;
  final String statusBgColor;
  final String statusFontColor;
  final int count;

  factory TaskStatusDataItem.fromJson(Map<String, dynamic> json) {
    return TaskStatusDataItem(
      statusId: _asInt(json['StatusId']),
      statusName: '${json['StatusName'] ?? ''}'.trim(),
      statusBgColor: '${json['StatusBGColor'] ?? ''}'.trim(),
      statusFontColor: '${json['StatusFColor'] ?? ''}'.trim(),
      count: _asInt(json['Count']),
    );
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
