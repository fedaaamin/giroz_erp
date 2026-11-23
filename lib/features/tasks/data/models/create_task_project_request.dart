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
  final List<String> subProjects;

  Map<String, dynamic> toJson() {
    return {
      'Title': title,
      'Description': description,
      'ParentProjectId': parentProjectId,
      'StartStatusId': startStatusId,
      'EndStatusId': endStatusId,
      'DepartmentIds': departmentIds,
      'StatusesIds': statusesIds,
      'SubProjects': subProjects,
    };
  }
}
