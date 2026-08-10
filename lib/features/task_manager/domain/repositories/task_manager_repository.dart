import 'package:giroz_erp/features/task_manager/domain/entities/assignment.dart';
import 'package:giroz_erp/features/task_manager/domain/entities/project.dart';
import 'package:giroz_erp/features/task_manager/domain/entities/task_item.dart';

abstract class TaskManagerRepository {
  Future<List<TaskItem>> getTasks();
  Future<TaskItem> addTask(TaskItem task);
  Future<TaskItem> updateTask(TaskItem task);

  Future<List<Project>> getProjects();
  Future<Project> addProject(Project project);
  Future<Project> updateProject(Project project);

  Future<List<Assignment>> getAssignments();
  Future<Assignment> addAssignment(Assignment assignment);
  Future<Assignment> updateAssignment(Assignment assignment);
}
