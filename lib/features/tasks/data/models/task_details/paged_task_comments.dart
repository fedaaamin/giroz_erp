import 'package:giroz_erp/features/tasks/data/models/task_details/task_comment.dart';

/// Paged payload from `GET /api/tasks/{id}/comments`.
class PagedTaskComments {
  const PagedTaskComments({
    this.items = const [],
    this.pageNumber = 1,
    this.pageSize = 10,
    this.totalCount = 0,
    this.totalPages = 0,
    this.hasNextPage = false,
  });

  final List<TaskComment> items;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasNextPage;

  factory PagedTaskComments.fromJson(Map<String, dynamic> json) {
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
    final items = <TaskComment>[];
    if (raw is List) {
      for (final entry in raw) {
        if (entry is Map) {
          items.add(TaskComment.fromJson(Map<String, dynamic>.from(entry)));
        }
      }
    }

    final pageNumber = asInt(json['PageNumber'] ?? 1);
    final pageSize = asInt(json['PageSize'] ?? 10);
    final totalCount = asInt(json['TotalCount']);
    final totalPages = asInt(json['TotalPages']);
    final flagged = asBool(json['HasNextPage']);
    final hasNext =
        flagged ||
        (totalPages > 0 && pageNumber < totalPages) ||
        (totalCount > 0 && pageNumber * pageSize < totalCount);

    return PagedTaskComments(
      items: items,
      pageNumber: pageNumber,
      pageSize: pageSize,
      totalCount: totalCount,
      totalPages: totalPages,
      hasNextPage: hasNext && items.isNotEmpty,
    );
  }
}
