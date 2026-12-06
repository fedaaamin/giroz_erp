/// One `Value` / `Text` row from project filters-lookup.
class TaskProjectLookupOption {
  const TaskProjectLookupOption({required this.value, required this.text});

  final String value;
  final String text;

  factory TaskProjectLookupOption.fromJson(Map<String, dynamic> json) {
    return TaskProjectLookupOption(
      value: '${json['Value'] ?? ''}'.trim(),
      text: '${json['Text'] ?? ''}'.trim(),
    );
  }
}

/// `GET /api/tasks/projects/filters-lookup` Data payload.
class TaskProjectFiltersLookup {
  const TaskProjectFiltersLookup({
    this.departments = const [],
    this.statuses = const [],
    this.priorities = const [],
    this.users = const [],
  });

  final List<TaskProjectLookupOption> departments;
  final List<TaskProjectLookupOption> statuses;
  final List<TaskProjectLookupOption> priorities;

  /// Kept for older screens; API may omit `Users`.
  final List<TaskProjectLookupOption> users;

  factory TaskProjectFiltersLookup.fromJson(Map<String, dynamic> json) {
    return TaskProjectFiltersLookup(
      departments: _options(json['Departments']),
      statuses: _options(json['Statuses']),
      priorities: _options(json['Priorities']),
      users: _options(json['Users']),
    );
  }

  static List<TaskProjectLookupOption> _options(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map)
          TaskProjectLookupOption.fromJson(Map<String, dynamic>.from(item)),
    ];
  }
}
