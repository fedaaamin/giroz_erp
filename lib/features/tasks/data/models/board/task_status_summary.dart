/// Status row from `GET /api/tasks/statuses`.
class TaskStatusSummary {
  const TaskStatusSummary({
    required this.id,
    required this.name,
    this.nameAr = '',
    this.isDefault = false,
    this.isEnd = false,
    this.isStart = false,
    this.backGroundColor = '',
    this.fontColor = '',
    this.sortOrder = 0,
    this.tasksCount = 0,
  });

  final int id;
  final String name;
  final String nameAr;
  final bool isDefault;
  final bool isEnd;
  final bool isStart;
  final String backGroundColor;
  final String fontColor;
  final int sortOrder;
  final int tasksCount;

  TaskStatusSummary copyWith({
    int? id,
    String? name,
    String? nameAr,
    bool? isDefault,
    bool? isEnd,
    bool? isStart,
    String? backGroundColor,
    String? fontColor,
    int? sortOrder,
    int? tasksCount,
  }) {
    return TaskStatusSummary(
      id: id ?? this.id,
      name: name ?? this.name,
      nameAr: nameAr ?? this.nameAr,
      isDefault: isDefault ?? this.isDefault,
      isEnd: isEnd ?? this.isEnd,
      isStart: isStart ?? this.isStart,
      backGroundColor: backGroundColor ?? this.backGroundColor,
      fontColor: fontColor ?? this.fontColor,
      sortOrder: sortOrder ?? this.sortOrder,
      tasksCount: tasksCount ?? this.tasksCount,
    );
  }

  factory TaskStatusSummary.fromJson(Map<String, dynamic> json) {
    return TaskStatusSummary(
      id: _asInt(json['Id']),
      name: '${json['Name'] ?? ''}'.trim(),
      nameAr: '${json['NameAr'] ?? ''}'.trim(),
      isDefault: _asBool(json['IsDefault']),
      isEnd: _asBool(json['IsEnd']),
      isStart: _asBool(json['IsStart']),
      backGroundColor:
          '${json['StatusBackGroundColor'] ?? json['BackGroundColor'] ?? ''}'
              .trim(),
      fontColor:
          '${json['StatusFontColor'] ?? json['FontColor'] ?? ''}'.trim(),
      sortOrder: _asInt(json['SortOrder']),
      tasksCount: _asInt(json['TasksCount']),
    );
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _asBool(Object? value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final text = value?.toString().trim().toLowerCase();
    return text == 'true' || text == '1';
  }
}

class PagedTaskStatusSummaries {
  const PagedTaskStatusSummaries({
    this.items = const [],
    this.pageNumber = 1,
    this.pageSize = 20,
    this.totalCount = 0,
    this.totalPages = 0,
    this.hasNextPage = false,
  });

  final List<TaskStatusSummary> items;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasNextPage;

  factory PagedTaskStatusSummaries.fromJson(Map<String, dynamic> json) {
    int asInt(Object? value) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value?.toString() ?? '') ?? 0;
    }

    bool asBool(Object? value) {
      if (value is bool) return value;
      if (value is num) return value != 0;
      final text = value?.toString().trim().toLowerCase();
      return text == 'true' || text == '1';
    }

    final raw = json['Items'];
    final items = <TaskStatusSummary>[];
    if (raw is List) {
      for (final entry in raw) {
        if (entry is Map) {
          items.add(
            TaskStatusSummary.fromJson(Map<String, dynamic>.from(entry)),
          );
        }
      }
    }

    final pageNumber = asInt(json['PageNumber'] ?? 1);
    final pageSize = asInt(json['PageSize'] ?? 20);
    final totalCount = asInt(json['TotalCount']);
    final totalPages = asInt(json['TotalPages']);
    final flagged = asBool(json['HasNextPage']);
    final hasNext =
        flagged ||
        (totalPages > 0 && pageNumber < totalPages) ||
        (totalCount > 0 && pageNumber * pageSize < totalCount) ||
        items.length >= pageSize;

    return PagedTaskStatusSummaries(
      items: items,
      pageNumber: pageNumber,
      pageSize: pageSize,
      totalCount: totalCount,
      totalPages: totalPages,
      hasNextPage: hasNext && items.isNotEmpty,
    );
  }
}
