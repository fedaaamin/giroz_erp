import 'package:giroz_erp/features/task_manager/data/datasources/local_datasource.dart';
import 'package:giroz_erp/features/task_manager/domain/entities/assignment.dart';
import 'package:giroz_erp/features/task_manager/domain/entities/project.dart';
import 'package:giroz_erp/features/task_manager/domain/entities/task_item.dart';
import 'package:giroz_erp/features/task_manager/domain/repositories/task_manager_repository.dart';

class TaskManagerRepositoryImpl implements TaskManagerRepository {
  TaskManagerRepositoryImpl(this._local);

  final TaskManagerLocalDataSource _local;

  @override
  Future<List<TaskItem>> getTasks() => _local.getTasks();

  @override
  Future<TaskItem> addTask(TaskItem task) => _local.addTask(task);

  @override
  Future<TaskItem> updateTask(TaskItem task) => _local.updateTask(task);

  @override
  Future<List<Project>> getProjects() => _local.getProjects();

  @override
  Future<Project> addProject(Project project) => _local.addProject(project);

  @override
  Future<Project> updateProject(Project project) =>
      _local.updateProject(project);

  @override
  Future<List<Assignment>> getAssignments() => _local.getAssignments();

  @override
  Future<Assignment> addAssignment(Assignment assignment) =>
      _local.addAssignment(assignment);

  @override
  Future<Assignment> updateAssignment(Assignment assignment) =>
      _local.updateAssignment(assignment);
}
