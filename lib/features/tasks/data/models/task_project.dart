import 'package:giroz_erp/core/networking/json_fields.dart';

/// API project / subproject from `GET /api/tasks/projects`.
class TaskProject {
  const TaskProject({
    required this.id,
    required this.title,
    this.description = '',
    this.parentProjectId,
    this.subCount = 0,
    this.startStatusId,
    this.endStatusId,
    this.startStatusName,
    this.endStatusName,
    this.statusesIds = const [],
    this.departmentIds = const [],
    this.userIds = const [],
    this.subProjects = const [],
    this.canAddSub = true,
  });

  final int id;
  final String title;
  final String description;
  final int? parentProjectId;
  final int subCount;
  final int? startStatusId;
  final int? endStatusId;
  final String? startStatusName;
  final String? endStatusName;
  final List<int> statusesIds;
  final List<int> departmentIds;
  final List<String> userIds;
  final List<TaskProject> subProjects;
  /// API `CanAddSub` — show add subproject + subproject cards when true.
  final bool canAddSub;

  bool get isRoot => parentProjectId == null || parentProjectId == 0;

  bool get hasSubprojects => subCount > 0 || subProjects.isNotEmpty;

  factory TaskProject.fromJson(Map<String, dynamic> json) {
    return TaskProject(
      id: _asInt(json['Id']),
      title: '${json['Title'] ?? ''}'.trim(),
      description: '${json['Description'] ?? ''}'.trim(),
      parentProjectId: _asNullableInt(json['ParentProjectId']),
      subCount: _asInt(json['SubCount']),
      startStatusId: _asNullableInt(json['StartStatusId']),
      endStatusId: _asNullableInt(json['EndStatusId']),
      startStatusName: _asNullableString(json['StartStatusName']),
      endStatusName: _asNullableString(json['EndStatusName']),
      statusesIds: _asIntList(json['StatusesIds']),
      departmentIds: _asIntList(json['DepartmentIds']),
      userIds: _asStringList(json['UserIds']),
      subProjects: _asProjectList(json['SubProjects']),
      canAddSub: jsonAt(json, 'CanAddSub') == null
          ? true
          : jsonFlag(jsonAt(json, 'CanAddSub')),
    );
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int? _asNullableInt(Object? value) {
    if (value == null) return null;
    final parsed = _asInt(value);
    return parsed == 0 ? 0 : parsed;
  }

  static String? _asNullableString(Object? value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static List<int> _asIntList(Object? value) {
    if (value is! List) return const [];
    return [for (final item in value) _asInt(item)];
  }

  static List<String> _asStringList(Object? value) {
    if (value is! List) return const [];
    return [
      for (final item in value) '${item ?? ''}'.trim(),
    ].where((e) => e.isNotEmpty).toList(growable: false);
  }

  static List<TaskProject> _asProjectList(Object? value) {
    if (value is! List) return const [];
    return [
      for (final item in value)
        if (item is Map) TaskProject.fromJson(Map<String, dynamic>.from(item)),
    ];
  }
}

class PagedTaskProjects {
  const PagedTaskProjects({
    this.items = const [],
    this.pageNumber = 1,
    this.pageSize = 20,
    this.totalCount = 0,
    this.totalPages = 0,
    this.hasNextPage = false,
  });

  final List<TaskProject> items;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasNextPage;

  factory PagedTaskProjects.fromJson(Map<String, dynamic> json) {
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
    final items = <TaskProject>[];
    if (raw is List) {
      for (final entry in raw) {
        if (entry is Map) {
          items.add(TaskProject.fromJson(Map<String, dynamic>.from(entry)));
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

    return PagedTaskProjects(
      items: items,
      pageNumber: pageNumber,
      pageSize: pageSize,
      totalCount: totalCount,
      totalPages: totalPages,
      hasNextPage: hasNext && items.isNotEmpty,
    );
  }
}
