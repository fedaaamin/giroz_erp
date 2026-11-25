class TaskActivityLog {
  const TaskActivityLog({
    required this.id,
    this.field = '',
    this.taskOldValue = '',
    this.taskNewValue = '',
    this.action = '',
    this.createdAt,
    this.userId = '',
    this.userName = '',
  });

  final int id;
  final String field;
  final String taskOldValue;
  final String taskNewValue;
  final String action;
  final DateTime? createdAt;
  final String userId;
  final String userName;

  factory TaskActivityLog.fromJson(Map<String, dynamic> json) {
    return TaskActivityLog(
      id: _asInt(json['Id']),
      field: _asText(json['Field']),
      taskOldValue: _asText(json['TaskOldValue']),
      taskNewValue: _asText(json['TaskNewValue']),
      action: _asText(json['Action']),
      createdAt: DateTime.tryParse('${json['CreatedAt'] ?? ''}'),
      userId: _asText(json['UserId']),
      userName: _asText(json['UserName']),
    );
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _asText(Object? value) {
    if (value == null) return '';
    final text = '$value'.trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return '';
    return text;
  }
}
