import 'package:giroz_erp/features/tasks/data/models/task_project.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/data/models/task_status_data_by_user.dart';
import 'package:giroz_erp/features/tasks/data/models/task_status_data_filter.dart';
import 'package:giroz_erp/features/tasks/data/models/task_status_data_item.dart';

enum ProjectHomeStatus { initial, loading, success, failure }

class ProjectHomeState {
  const ProjectHomeState({
    this.status = ProjectHomeStatus.initial,
    this.project,
    this.startStatusLabel = '',
    this.endStatusLabel = '',
    this.statusLabels = const [],
    this.departmentLabels = const [],
    this.userLabels = const [],
    this.statusData = const [],
    this.statusDataByUsers = const [],
    this.filter = const TaskStatusDataFilter(projectId: 0),
    this.lookup = const TaskProjectFiltersLookup(),
    this.statusDataLoading = false,
    this.errorMessage,
  });

  final ProjectHomeStatus status;
  final TaskProject? project;
  final String startStatusLabel;
  final String endStatusLabel;
  final List<String> statusLabels;
  final List<String> departmentLabels;
  final List<String> userLabels;
  final List<TaskStatusDataItem> statusData;
  final List<TaskStatusDataByUser> statusDataByUsers;
  final TaskStatusDataFilter filter;
  final TaskProjectFiltersLookup lookup;
  final bool statusDataLoading;
  final String? errorMessage;

  bool get isLoading => status == ProjectHomeStatus.loading;

  bool get hasError => status == ProjectHomeStatus.failure;

  bool get isSuccess => status == ProjectHomeStatus.success;

  ProjectHomeState copyWith({
    ProjectHomeStatus? status,
    TaskProject? project,
    String? startStatusLabel,
    String? endStatusLabel,
    List<String>? statusLabels,
    List<String>? departmentLabels,
    List<String>? userLabels,
    List<TaskStatusDataItem>? statusData,
    List<TaskStatusDataByUser>? statusDataByUsers,
    TaskStatusDataFilter? filter,
    TaskProjectFiltersLookup? lookup,
    bool? statusDataLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProjectHomeState(
      status: status ?? this.status,
      project: project ?? this.project,
      startStatusLabel: startStatusLabel ?? this.startStatusLabel,
      endStatusLabel: endStatusLabel ?? this.endStatusLabel,
      statusLabels: statusLabels ?? this.statusLabels,
      departmentLabels: departmentLabels ?? this.departmentLabels,
      userLabels: userLabels ?? this.userLabels,
      statusData: statusData ?? this.statusData,
      statusDataByUsers: statusDataByUsers ?? this.statusDataByUsers,
      filter: filter ?? this.filter,
      lookup: lookup ?? this.lookup,
      statusDataLoading: statusDataLoading ?? this.statusDataLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
