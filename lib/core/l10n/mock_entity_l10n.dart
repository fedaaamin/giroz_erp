import 'package:flutter/widgets.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';

extension LocalizedBoardTaskX on BoardTask {
  BoardTask localized(BuildContext context) => copyWith(
        title: title.mock(context),
        description: description.mock(context),
        priority: priority.mock(context),
        dueDate: dueDate.mock(context),
        assignees: mockL10nList(context, assignees),
        categoryPath: categoryPath.mock(context),
        subtasks: [
          for (final s in subtasks)
            TaskSubItem(
              title: s.title.mock(context),
              description: s.description.mock(context),
              status: s.status,
              priority: s.priority.mock(context),
              date: s.date.mock(context),
            ),
        ],
      );
}
