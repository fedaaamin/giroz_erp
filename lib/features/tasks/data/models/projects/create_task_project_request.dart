/// Nested subproject in POST `/api/tasks/projects`.
class CreateTaskProjectNestedRequest {
  const CreateTaskProjectNestedRequest({
    required this.title,
    this.description = '',
    this.startStatusId = 0,
    this.endStatusId = 0,
    this.departmentIds = const [],
    this.statusesIds = const [],
  });

  final String title;
  final String description;
  final int startStatusId;
  final int endStatusId;
  final List<int> departmentIds;
  final List<int> statusesIds;

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'startStatusId': startStatusId,
      'endStatusId': endStatusId,
      'departmentIds': departmentIds,
      'statusesIds': statusesIds,
    };
  }

  CreateTaskProjectNestedRequest copyWith({
    String? title,
    String? description,
    int? startStatusId,
    int? endStatusId,
    List<int>? departmentIds,
    List<int>? statusesIds,
  }) {
    return CreateTaskProjectNestedRequest(
      title: title ?? this.title,
      description: description ?? this.description,
      startStatusId: startStatusId ?? this.startStatusId,
      endStatusId: endStatusId ?? this.endStatusId,
      departmentIds: departmentIds ?? this.departmentIds,
      statusesIds: statusesIds ?? this.statusesIds,
    );
  }
}

/// POST body for `/api/tasks/projects`.
class CreateTaskProjectRequest {
  const CreateTaskProjectRequest({
    required this.title,
    this.description = '',
    this.parentProjectId = 0,
    this.startStatusId = 0,
    this.endStatusId = 0,
    this.departmentIds = const [],
    this.statusesIds = const [],
    this.subProjects = const [],
  });

  final String title;
  final String description;
  final int parentProjectId;
  final int startStatusId;
  final int endStatusId;
  final List<int> departmentIds;
  final List<int> statusesIds;
  final List<CreateTaskProjectNestedRequest> subProjects;

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      if (parentProjectId != 0) 'ParentProjectId': parentProjectId,
      'startStatusId': startStatusId,
      'endStatusId': endStatusId,
      'departmentIds': departmentIds,
      'statusesIds': statusesIds,
      if (subProjects.isNotEmpty)
        'subProjects': [
          for (final sub in subProjects) sub.toJson(),
        ],
    };
  }
}
