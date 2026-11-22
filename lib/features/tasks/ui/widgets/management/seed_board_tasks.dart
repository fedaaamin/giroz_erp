import 'package:giroz_erp/features/tasks/data/models/board_task.dart';

/// Mock project ids used only for seed scoping demos.
abstract final class SeedMockProjectIds {
  static const int rootA = 1;
  static const int rootB = 2;
  static const int subA1 = 101;
}

final seedBoardTasks = <BoardTask>[
  BoardTask(
    id: 'pt1',
    projectId: SeedMockProjectIds.rootA,
    title: 'UI Implementation',
    description:
        'Setting up the project repository and main screen user interfaces.',
    status: TaskBoardStatus.inProgress,
    dueDate: '09-06-2026',
    dueAt: DateTime(2026, 6, 9),
    priority: 'Urgent',
    assignees: const ['Ahmed Hassan', 'Michael Chen'],
    subtasks: const [
      TaskSubItem(
        title: 'Define folder structure',
        description: 'Create src, assets, and components folders.',
        priority: 'High',
      ),
      TaskSubItem(
        title: 'Initialize Git',
        description: 'Set up .gitignore and first commit.',
        status: TaskBoardStatus.complete,
      ),
      TaskSubItem(
        title: 'Setup CI/CD',
        description: 'Configure GitHub Actions workflow.',
        priority: 'Urgent',
      ),
    ],
  ),
  BoardTask(
    id: 'pt2',
    projectId: SeedMockProjectIds.rootA,
    title: 'Task 2',
    description: 'Designing initial wireframes.',
    status: TaskBoardStatus.todo,
    dueDate: '08-06-2026',
    dueAt: DateTime(2026, 6, 8),
    progress: 30,
    subtasks: const [
      TaskSubItem(
        title: 'User Flow Mapping',
        description: 'Sketch out navigation paths.',
        status: TaskBoardStatus.complete,
      ),
      TaskSubItem(
        title: 'Low-fi Wireframes',
        description: 'Create grayscale mockups.',
        status: TaskBoardStatus.inProgress,
        priority: 'High',
      ),
      TaskSubItem(
        title: 'Feedback round 1',
        description: 'Present to product owner.',
      ),
      TaskSubItem(
        title: 'Moodboard creation',
        description: 'Inspiration for UI visuals.',
        priority: 'Low',
      ),
      TaskSubItem(
        title: 'Style guide draft',
        description: 'Colors, typography and grid.',
      ),
    ],
  ),
  BoardTask(
    id: 'pt3',
    projectId: SeedMockProjectIds.subA1,
    title: 'Task 3',
    description: 'User research interviews.',
    status: TaskBoardStatus.todo,
    dueDate: '09-06-2026',
    dueAt: DateTime(2026, 6, 9),
    subtasks: const [
      TaskSubItem(
        title: 'Recruit participants',
        description: 'Email potential interviewees.',
        date: '09-06-2026',
      ),
      TaskSubItem(
        title: 'Draft script',
        description: 'Prepare interview questions.',
        priority: 'High',
        date: '09-06-2026',
      ),
    ],
  ),
  BoardTask(
    id: 'pt4',
    projectId: SeedMockProjectIds.subA1,
    title: 'Task 4',
    description: 'Competitor analysis.',
    status: TaskBoardStatus.todo,
    dueDate: '09-06-2026',
    dueAt: DateTime(2026, 6, 9),
    subtasks: const [
      TaskSubItem(title: 'S1', description: 'a'),
      TaskSubItem(title: 'S2', description: 'b'),
      TaskSubItem(title: 'S3', description: 'c'),
      TaskSubItem(title: 'S4', description: 'd'),
    ],
  ),
  BoardTask(
    id: 'pt5',
    projectId: SeedMockProjectIds.rootB,
    title: 'Task 5',
    description: 'Information architecture.',
    status: TaskBoardStatus.pending,
    dueDate: '09-06-2026',
    dueAt: DateTime(2026, 6, 9),
    subtasks: const [TaskSubItem(title: 'S1', description: 'a')],
  ),
  // June 6 — many tasks for +N indicator
  for (var i = 0; i < 9; i++)
    BoardTask(
      id: 'j6-$i',
      projectId: i.isEven
          ? SeedMockProjectIds.rootA
          : SeedMockProjectIds.rootB,
      title: 'Sprint item ${i + 1}',
      description: 'Queued work for June 6.',
      status: i % 3 == 0
          ? TaskBoardStatus.todo
          : i % 3 == 1
              ? TaskBoardStatus.inProgress
              : TaskBoardStatus.pending,
      dueDate: '06-06-2026',
      dueAt: DateTime(2026, 6, 6),
    ),
  const BoardTask(
    id: 'pt6',
    projectId: SeedMockProjectIds.rootB,
    title: 'Task 6',
    description: 'Updating continuous documentation...',
    status: TaskBoardStatus.pending,
    dueDate: 'Tomorrow',
    dueAt: null,
  ),
  BoardTask(
    id: 'pt7',
    projectId: SeedMockProjectIds.rootA,
    title: 'Task 7',
    description: 'Finishing UI components...',
    status: TaskBoardStatus.inProgress,
    dueDate: '10-06-2026',
    dueAt: DateTime(2026, 6, 10),
    progress: 65,
    subtasks: const [
      TaskSubItem(title: 'S1', description: 'a'),
      TaskSubItem(title: 'S2', description: 'b'),
      TaskSubItem(title: 'S3', description: 'c'),
      TaskSubItem(title: 'S4', description: 'd'),
      TaskSubItem(title: 'S5', description: 'e'),
      TaskSubItem(title: 'S6', description: 'f'),
    ],
  ),
  BoardTask(
    id: 'pt8',
    projectId: SeedMockProjectIds.subA1,
    title: 'Task 8',
    description: 'Client feedback session.',
    status: TaskBoardStatus.todo,
    dueDate: '11-06-2026',
    dueAt: DateTime(2026, 6, 11),
    subtasks: const [
      TaskSubItem(title: 'S1', description: 'a'),
      TaskSubItem(title: 'S2', description: 'b'),
    ],
  ),
  BoardTask(
    id: 'pt9',
    projectId: SeedMockProjectIds.rootB,
    title: 'Task 9',
    description: 'Accessibility audit.',
    status: TaskBoardStatus.todo,
    dueDate: '12-06-2026',
    dueAt: DateTime(2026, 6, 12),
    subtasks: const [
      TaskSubItem(title: 'S1', description: 'a'),
      TaskSubItem(title: 'S2', description: 'b'),
      TaskSubItem(title: 'S3', description: 'c'),
    ],
  ),
  BoardTask(
    id: 'pt10',
    projectId: SeedMockProjectIds.rootA,
    title: 'Task 10',
    description: 'Final prototype review.',
    status: TaskBoardStatus.todo,
    dueDate: '12-06-2026',
    dueAt: DateTime(2026, 6, 12),
    subtasks: const [TaskSubItem(title: 'S1', description: 'a')],
  ),
  // June 20 — another busy day
  for (var i = 0; i < 9; i++)
    BoardTask(
      id: 'j20-$i',
      projectId: i % 3 == 0
          ? SeedMockProjectIds.rootA
          : i % 3 == 1
              ? SeedMockProjectIds.rootB
              : SeedMockProjectIds.subA1,
      title: 'Release item ${i + 1}',
      description: 'Queued work for June 20.',
      status: i.isEven ? TaskBoardStatus.todo : TaskBoardStatus.complete,
      dueDate: '20-06-2026',
      dueAt: DateTime(2026, 6, 20),
    ),
];
