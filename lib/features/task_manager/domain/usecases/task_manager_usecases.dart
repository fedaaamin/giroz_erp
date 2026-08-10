import 'package:giroz_erp/features/task_manager/domain/entities/assignment.dart';
import 'package:giroz_erp/features/task_manager/domain/entities/project.dart';
import 'package:giroz_erp/features/task_manager/domain/entities/task_item.dart';
import 'package:giroz_erp/features/task_manager/domain/repositories/task_manager_repository.dart';

class GetTasks {
  const GetTasks(this._repository);
  final TaskManagerRepository _repository;
  Future<List<TaskItem>> call() => _repository.getTasks();
}

class AddTask {
  const AddTask(this._repository);
  final TaskManagerRepository _repository;
  Future<TaskItem> call(TaskItem task) => _repository.addTask(task);
}

class UpdateTask {
  const UpdateTask(this._repository);
  final TaskManagerRepository _repository;
  Future<TaskItem> call(TaskItem task) => _repository.updateTask(task);
}

class GetProjects {
  const GetProjects(this._repository);
  final TaskManagerRepository _repository;
  Future<List<Project>> call() => _repository.getProjects();
}

class AddProject {
  const AddProject(this._repository);
  final TaskManagerRepository _repository;
  Future<Project> call(Project project) => _repository.addProject(project);
}

class UpdateProject {
  const UpdateProject(this._repository);
  final TaskManagerRepository _repository;
  Future<Project> call(Project project) => _repository.updateProject(project);
}

class GetAssignments {
  const GetAssignments(this._repository);
  final TaskManagerRepository _repository;
  Future<List<Assignment>> call() => _repository.getAssignments();
}

class AddAssignment {
  const AddAssignment(this._repository);
  final TaskManagerRepository _repository;
  Future<Assignment> call(Assignment assignment) =>
      _repository.addAssignment(assignment);
}

class UpdateAssignment {
  const UpdateAssignment(this._repository);
  final TaskManagerRepository _repository;
  Future<Assignment> call(Assignment assignment) =>
      _repository.updateAssignment(assignment);
}
