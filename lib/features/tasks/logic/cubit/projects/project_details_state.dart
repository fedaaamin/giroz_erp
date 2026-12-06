import 'package:giroz_erp/features/tasks/data/models/projects/task_project.dart';

enum ProjectDetailsStatus { initial, loading, success, failure }

class ProjectDetailsState {
  const ProjectDetailsState({
    this.status = ProjectDetailsStatus.initial,
    this.project,
    this.startStatusLabel = '',
    this.endStatusLabel = '',
    this.statusLabels = const [],
    this.departmentLabels = const [],
    this.userLabels = const [],
    this.errorMessage,
  });

  final ProjectDetailsStatus status;
  final TaskProject? project;
  final String startStatusLabel;
  final String endStatusLabel;
  final List<String> statusLabels;
  final List<String> departmentLabels;
  final List<String> userLabels;
  final String? errorMessage;

  bool get isLoading => status == ProjectDetailsStatus.loading;

  bool get hasError => status == ProjectDetailsStatus.failure;

  bool get isSuccess => status == ProjectDetailsStatus.success;

  ProjectDetailsState copyWith({
    ProjectDetailsStatus? status,
    TaskProject? project,
    String? startStatusLabel,
    String? endStatusLabel,
    List<String>? statusLabels,
    List<String>? departmentLabels,
    List<String>? userLabels,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProjectDetailsState(
      status: status ?? this.status,
      project: project ?? this.project,
      startStatusLabel: startStatusLabel ?? this.startStatusLabel,
      endStatusLabel: endStatusLabel ?? this.endStatusLabel,
      statusLabels: statusLabels ?? this.statusLabels,
      departmentLabels: departmentLabels ?? this.departmentLabels,
      userLabels: userLabels ?? this.userLabels,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
