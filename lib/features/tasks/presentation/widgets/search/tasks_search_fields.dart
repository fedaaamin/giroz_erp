import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/domain/entities/task_assignees.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/search/tasks_search_field_deco.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TasksSearchFields extends StatelessWidget {
  const TasksSearchFields({
    super.key,
    required this.queryCtrl,
    required this.user,
    required this.status,
    required this.priority,
    required this.startLabel,
    required this.endLabel,
    required this.startEmpty,
    required this.endEmpty,
    required this.priorities,
    required this.priorityLabel,
    required this.onSubmit,
    required this.onUser,
    required this.onStatus,
    required this.onPriority,
    required this.onStart,
    required this.onEnd,
  });

  final TextEditingController queryCtrl;
  final String? user;
  final TaskBoardStatus? status;
  final String? priority;
  final String startLabel;
  final String endLabel;
  final bool startEmpty;
  final bool endEmpty;
  final List<String> priorities;
  final String Function(String) priorityLabel;
  final VoidCallback onSubmit;
  final ValueChanged<String?> onUser;
  final ValueChanged<TaskBoardStatus?> onStatus;
  final ValueChanged<String?> onPriority;
  final VoidCallback onStart;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final wide = MediaQuery.sizeOf(context).width >= 720;

    final searchField = TextField(
      controller: queryCtrl,
      textInputAction: TextInputAction.search,
      decoration: tasksSearchFieldDeco(context, l10n.searchDots).copyWith(
        suffixIcon: IconButton(
          onPressed: onSubmit,
          icon: Icon(Icons.search_rounded, color: scheme.onSurfaceVariant),
        ),
      ),
      onSubmitted: (_) => onSubmit(),
    );

    final userField = TasksSearchDropdown<String?>(
      value: user,
      hint: l10n.selectUser,
      items: [
        DropdownMenuItem(value: null, child: Text(l10n.selectUser)),
        ...TaskAssignees.names.map(
          (n) => DropdownMenuItem(
            value: n,
            child: Text(
              TaskAssignees.label(context, n),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
      onChanged: onUser,
    );

    final statusField = TasksSearchDropdown<TaskBoardStatus?>(
      value: status,
      hint: l10n.selectStatus,
      items: [
        DropdownMenuItem(value: null, child: Text(l10n.selectStatus)),
        ...TaskBoardStatus.values.map(
          (s) => DropdownMenuItem(
            value: s,
            child: Text(TaskBoardCard.statusLabel(s, context)),
          ),
        ),
      ],
      onChanged: onStatus,
    );

    final priorityField = TasksSearchDropdown<String?>(
      value: priority,
      hint: l10n.selectPriority,
      items: [
        DropdownMenuItem(value: null, child: Text(l10n.selectPriority)),
        ...priorities.map(
          (p) => DropdownMenuItem(value: p, child: Text(priorityLabel(p))),
        ),
      ],
      onChanged: onPriority,
    );

    final startField = TasksSearchDateField(
      label: startLabel,
      empty: startEmpty,
      onTap: onStart,
    );
    final endField = TasksSearchDateField(
      label: endLabel,
      empty: endEmpty,
      onTap: onEnd,
    );

    if (wide) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(flex: 3, child: searchField),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: userField),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: statusField),
              const SizedBox(width: 12),
              Expanded(child: priorityField),
              const SizedBox(width: 12),
              Expanded(child: startField),
              const SizedBox(width: 12),
              Expanded(child: endField),
            ],
          ),
        ],
      );
    }

    return Column(
      children: [
        searchField,
        const SizedBox(height: 12),
        userField,
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: statusField),
            const SizedBox(width: 12),
            Expanded(child: priorityField),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: startField),
            const SizedBox(width: 12),
            Expanded(child: endField),
          ],
        ),
      ],
    );
  }
}

class TasksSearchDropdown<T> extends StatelessWidget {
  const TasksSearchDropdown({
    super.key,
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
  });

  final T? value;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: tasksSearchFieldDeco(context, hint),
      icon: Icon(
        Icons.keyboard_arrow_down_rounded,
        color: scheme.onSurfaceVariant,
      ),
      hint: Text(
        hint,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: scheme.onSurfaceVariant),
      ),
      items: items,
      onChanged: onChanged,
    );
  }
}

class TasksSearchDateField extends StatelessWidget {
  const TasksSearchDateField({
    super.key,
    required this.label,
    required this.empty,
    required this.onTap,
  });

  final String label;
  final bool empty;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: InputDecorator(
        decoration: tasksSearchFieldDeco(context, l10n.dateTimeHint).copyWith(
          suffixIcon: Icon(
            Icons.calendar_month_outlined,
            size: 20,
            color: scheme.onSurfaceVariant,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            color: empty ? scheme.onSurfaceVariant : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}
