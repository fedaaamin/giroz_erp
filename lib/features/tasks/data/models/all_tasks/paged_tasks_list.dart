import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widget_item.dart';

/// Paged payload from `GET /api/tasks/list`.
class PagedTasksList {
  const PagedTasksList({
    this.items = const [],
    this.pageNumber = 1,
    this.pageSize = 20,
    this.totalCount = 0,
    this.totalPages = 0,
    this.hasNextPage = false,
  });

  final List<TaskDashboardWidgetItem> items;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasNextPage;

  factory PagedTasksList.fromJson(Map<String, dynamic> json) {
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
    final items = <TaskDashboardWidgetItem>[];
    if (raw is List) {
      for (final entry in raw) {
        if (entry is Map) {
          items.add(
            TaskDashboardWidgetItem.fromJson(Map<String, dynamic>.from(entry)),
          );
        }
      }
    }

    final pageNumber = asInt(json['PageNumber'] ?? 1);
    final pageSize = asInt(json['PageSize'] ?? 20);
    final totalCount = asInt(json['TotalCount']);
    final totalPages = asInt(json['TotalPages']);
    final hasFlag = json.containsKey('HasNextPage');
    final flagged = asBool(json['HasNextPage']);
    final hasNext = hasFlag
        ? flagged
        : (totalPages > 0 && pageNumber < totalPages) ||
              (totalCount > 0 && pageNumber * pageSize < totalCount) ||
              items.length >= pageSize;

    return PagedTasksList(
      items: items,
      pageNumber: pageNumber,
      pageSize: pageSize,
      totalCount: totalCount,
      totalPages: totalPages,
      hasNextPage: hasNext && items.isNotEmpty,
    );
  }
}
