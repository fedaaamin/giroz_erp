import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/features/task_manager/domain/entities/assignment.dart';
import 'package:giroz_erp/features/task_manager/domain/entities/project.dart';
import 'package:giroz_erp/features/task_manager/domain/entities/task_item.dart';

class TaskManagerLocalDataSource {
  TaskManagerLocalDataSource() {
    _seed();
  }

  final List<TaskItem> _tasks = [];
  final List<Project> _projects = [];
  final List<Assignment> _assignments = [];

  void _seed() {
    final now = DateTime.now();
    _projects.addAll([
      Project(
        id: 'pr1',
        name: 'ERP Mobile Rollout',
        owner: 'Yousef Nabil',
        status: 'In Progress',
        progress: 0.45,
        startDate: now.subtract(const Duration(days: 40)),
      ),
      Project(
        id: 'pr2',
        name: 'CRM Pipeline Cleanup',
        owner: 'Omar Khaled',
        status: 'Open',
        progress: 0.15,
        startDate: now.subtract(const Duration(days: 10)),
      ),
      Project(
        id: 'pr3',
        name: 'HR Attendance Sync',
        owner: 'Lina Farouk',
        status: 'Completed',
        progress: 1,
        startDate: now.subtract(const Duration(days: 90)),
      ),
    ]);

    _tasks.addAll([
      TaskItem(
        id: 't1',
        title: 'Wire sales mock repository',
        projectName: 'ERP Mobile Rollout',
        assignee: 'Yousef Nabil',
        priority: 'High',
        status: 'In Progress',
        dueDate: now.add(const Duration(days: 2)),
      ),
      TaskItem(
        id: 't2',
        title: 'Prepare leave approval flow',
        projectName: 'HR Attendance Sync',
        assignee: 'Lina Farouk',
        priority: 'Medium',
        status: 'Completed',
        dueDate: now.subtract(const Duration(days: 5)),
      ),
      TaskItem(
        id: 't3',
        title: 'Qualify inbound leads',
        projectName: 'CRM Pipeline Cleanup',
        assignee: 'Omar Khaled',
        priority: 'High',
        status: 'Open',
        dueDate: now.add(const Duration(days: 4)),
      ),
      TaskItem(
        id: 't4',
        title: 'Write localization keys',
        projectName: 'ERP Mobile Rollout',
        assignee: 'Sara Al Hassani',
        priority: 'Low',
        status: 'Open',
        dueDate: now.add(const Duration(days: 7)),
      ),
    ]);

    _assignments.addAll([
      Assignment(
        id: 'as1',
        taskTitle: 'Wire sales mock repository',
        assignee: 'Yousef Nabil',
        role: 'Owner',
        status: 'Active',
        assignedAt: now.subtract(const Duration(days: 3)),
      ),
      Assignment(
        id: 'as2',
        taskTitle: 'Qualify inbound leads',
        assignee: 'Omar Khaled',
        role: 'Contributor',
        status: 'Active',
        assignedAt: now.subtract(const Duration(days: 1)),
      ),
      Assignment(
        id: 'as3',
        taskTitle: 'Prepare leave approval flow',
        assignee: 'Lina Farouk',
        role: 'Reviewer',
        status: 'Closed',
        assignedAt: now.subtract(const Duration(days: 12)),
      ),
    ]);
  }

  Future<void> _delay() => Future<void>.delayed(AppConstants.mockLatency);

  Future<List<TaskItem>> getTasks() async {
    await _delay();
    return List.unmodifiable(_tasks);
  }

  Future<TaskItem> addTask(TaskItem task) async {
    await _delay();
    _tasks.insert(0, task);
    return task;
  }

  Future<TaskItem> updateTask(TaskItem task) async {
    await _delay();
    final index = _tasks.indexWhere((e) => e.id == task.id);
    if (index == -1) throw StateError('Task not found');
    _tasks[index] = task;
    return task;
  }

  Future<List<Project>> getProjects() async {
    await _delay();
    return List.unmodifiable(_projects);
  }

  Future<Project> addProject(Project project) async {
    await _delay();
    _projects.insert(0, project);
    return project;
  }

  Future<Project> updateProject(Project project) async {
    await _delay();
    final index = _projects.indexWhere((e) => e.id == project.id);
    if (index == -1) throw StateError('Project not found');
    _projects[index] = project;
    return project;
  }

  Future<List<Assignment>> getAssignments() async {
    await _delay();
    return List.unmodifiable(_assignments);
  }

  Future<Assignment> addAssignment(Assignment assignment) async {
    await _delay();
    _assignments.insert(0, assignment);
    return assignment;
  }

  Future<Assignment> updateAssignment(Assignment assignment) async {
    await _delay();
    final index = _assignments.indexWhere((e) => e.id == assignment.id);
    if (index == -1) throw StateError('Assignment not found');
    _assignments[index] = assignment;
    return assignment;
  }
}
