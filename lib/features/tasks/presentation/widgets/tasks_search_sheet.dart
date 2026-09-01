import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/domain/entities/task_assignees.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class TasksSearchFilters {
  const TasksSearchFilters({
    this.query = '',
    this.user,
    this.status,
    this.priority,
    this.start,
    this.end,
  });

  final String query;
  final String? user;
  final TaskBoardStatus? status;
  final String? priority;
  final DateTime? start;
  final DateTime? end;

  static const empty = TasksSearchFilters();

  bool get isEmpty =>
      query.trim().isEmpty &&
      user == null &&
      status == null &&
      priority == null &&
      start == null &&
      end == null;

  List<BoardTask> apply(List<BoardTask> tasks) {
    if (isEmpty) return tasks;
    final q = query.trim().toLowerCase();
    return tasks.where((t) {
      if (q.isNotEmpty) {
        final hay =
            '${t.title} ${t.description} ${t.categoryPath ?? ''}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      if (user != null && !t.assignees.contains(user)) return false;
      if (status != null && t.status != status) return false;
      if (priority != null) {
        final p = t.priority ?? 'Medium';
        if (p != priority) return false;
      }
      final day = t.calendarDay ?? t.dueAt;
      if (start != null && day != null && day.isBefore(start!)) return false;
      if (end != null && day != null && day.isAfter(end!)) return false;
      if ((start != null || end != null) && day == null) return false;
      return true;
    }).toList(growable: false);
  }
}

Future<TasksSearchFilters?> showTasksSearchSheet({
  required BuildContext context,
  required TasksSearchFilters initial,
}) {
  return showModalBottomSheet<TasksSearchFilters>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => _TasksSearchSheet(initial: initial),
  );
}

class _TasksSearchSheet extends StatefulWidget {
  const _TasksSearchSheet({required this.initial});

  final TasksSearchFilters initial;

  @override
  State<_TasksSearchSheet> createState() => _TasksSearchSheetState();
}

class _TasksSearchSheetState extends State<_TasksSearchSheet> {
  late final TextEditingController _queryCtrl;
  String? _user;
  TaskBoardStatus? _status;
  String? _priority;
  DateTime? _start;
  DateTime? _end;

  static const _priorities = ['Urgent', 'High', 'Medium', 'Low'];

  @override
  void initState() {
    super.initState();
    _queryCtrl = TextEditingController(text: widget.initial.query);
    _user = widget.initial.user;
    _status = widget.initial.status;
    _priority = widget.initial.priority;
    _start = widget.initial.start;
    _end = widget.initial.end;
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  TasksSearchFilters _build() => TasksSearchFilters(
        query: _queryCtrl.text.trim(),
        user: _user,
        status: _status,
        priority: _priority,
        start: _start,
        end: _end,
      );

  void _reset() {
    setState(() {
      _queryCtrl.clear();
      _user = null;
      _status = null;
      _priority = null;
      _start = null;
      _end = null;
    });
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final base = isStart ? _start : _end;
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: base ?? DateTime.now(),
      firstDate: isStart ? DateTime(2020) : (_start ?? DateTime(2020)),
      lastDate: DateTime(2100),
    );
    if (pickedDate == null || !mounted) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(base ?? DateTime.now()),
    );
    if (!mounted) return;
    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime?.hour ?? 0,
      pickedTime?.minute ?? 0,
    );
    setState(() {
      if (isStart) {
        _start = combined;
        if (_end != null && _end!.isBefore(combined)) _end = combined;
      } else {
        _end = combined;
      }
    });
  }

  String _formatDateTime(DateTime? value, String hint) {
    if (value == null) return hint;
    return DateFormat('MM/dd/yyyy hh:mm a').format(value);
  }

  String _priorityLabel(String p, AppLocalizations l10n) => switch (p) {
        'Urgent' => l10n.urgent,
        'High' => l10n.high,
        'Medium' => l10n.medium,
        'Low' => l10n.low,
        _ => p,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final surface = isDark ? scheme.surface : const Color(0xFFF9F9FF);
    final wide = MediaQuery.sizeOf(context).width >= 720;

    InputDecoration fieldDeco(String hint) => InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: isDark ? scheme.surfaceContainerLowest : Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        );

    Widget dropdown<T>({
      required T? value,
      required String hint,
      required List<DropdownMenuItem<T>> items,
      required ValueChanged<T?> onChanged,
    }) {
      return DropdownButtonFormField<T>(
        initialValue: value,
        isExpanded: true,
        decoration: fieldDeco(hint),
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

    Widget dateField({
      required DateTime? value,
      required VoidCallback onTap,
    }) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: InputDecorator(
          decoration: fieldDeco(l10n.dateTimeHint).copyWith(
            suffixIcon: Icon(
              Icons.calendar_month_outlined,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
          ),
          child: Text(
            _formatDateTime(value, l10n.dateTimeHint),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              color: value == null
                  ? scheme.onSurfaceVariant
                  : scheme.onSurface,
            ),
          ),
        ),
      );
    }

    final searchField = TextField(
      controller: _queryCtrl,
      textInputAction: TextInputAction.search,
      decoration: fieldDeco(l10n.searchDots).copyWith(
        suffixIcon: IconButton(
          onPressed: () => Navigator.pop(context, _build()),
          icon: Icon(Icons.search_rounded, color: scheme.onSurfaceVariant),
        ),
      ),
      onSubmitted: (_) => Navigator.pop(context, _build()),
    );

    final userField = dropdown<String?>(
      value: _user,
      hint: l10n.selectUser,
      items: [
        DropdownMenuItem(value: null, child: Text(l10n.selectUser)),
        ...TaskAssignees.names.map(
          (n) => DropdownMenuItem(
            value: n,
            child: Text(TaskAssignees.label(context, n), overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
      onChanged: (v) => setState(() => _user = v),
    );

    final statusField = dropdown<TaskBoardStatus?>(
      value: _status,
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
      onChanged: (v) => setState(() => _status = v),
    );

    final priorityField = dropdown<String?>(
      value: _priority,
      hint: l10n.selectPriority,
      items: [
        DropdownMenuItem(value: null, child: Text(l10n.selectPriority)),
        ..._priorities.map(
          (p) => DropdownMenuItem(
            value: p,
            child: Text(_priorityLabel(p, l10n)),
          ),
        ),
      ],
      onChanged: (v) => setState(() => _priority = v),
    );

    final startField = dateField(
      value: _start,
      onTap: () => _pickDateTime(isStart: true),
    );
    final endField = dateField(
      value: _end,
      onTap: () => _pickDateTime(isStart: false),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 960,
            maxHeight: MediaQuery.sizeOf(context).height * 0.92,
          ),
          child: Material(
            color: surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 48,
                      height: 5,
                      decoration: BoxDecoration(
                        color: scheme.outlineVariant.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.tasksSearch,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? scheme.onSurface
                                : AppColors.onSurface,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          if (wide) ...[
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
                          ] else ...[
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
                          const SizedBox(height: 20),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                SizedBox(
                                  height: 44,
                                  child: FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(context, _build()),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.onSurface,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 28,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: Text(
                                      l10n.filter,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: 44,
                                  child: FilledButton(
                                    onPressed: () {
                                      _reset();
                                      Navigator.pop(
                                        context,
                                        TasksSearchFilters.empty,
                                      );
                                    },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.accentGreen,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 28,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: Text(
                                      l10n.reset,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
