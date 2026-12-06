import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/all_tasks/tasks_search_filters.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/all_tasks/tasks_search_actions.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/all_tasks/tasks_search_fields.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

export 'package:giroz_erp/features/tasks/data/models/all_tasks/tasks_search_filters.dart';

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
                          TasksSearchFields(
                            queryCtrl: _queryCtrl,
                            user: _user,
                            status: _status,
                            priority: _priority,
                            startLabel: _formatDateTime(
                              _start,
                              l10n.dateTimeHint,
                            ),
                            endLabel: _formatDateTime(_end, l10n.dateTimeHint),
                            startEmpty: _start == null,
                            endEmpty: _end == null,
                            priorities: _priorities,
                            priorityLabel: (p) => _priorityLabel(p, l10n),
                            onSubmit: () => Navigator.pop(context, _build()),
                            onUser: (v) => setState(() => _user = v),
                            onStatus: (v) => setState(() => _status = v),
                            onPriority: (v) => setState(() => _priority = v),
                            onStart: () => _pickDateTime(isStart: true),
                            onEnd: () => _pickDateTime(isStart: false),
                          ),
                          const SizedBox(height: 20),
                          TasksSearchActions(
                            onFilter: () => Navigator.pop(context, _build()),
                            onReset: () {
                              _reset();
                              Navigator.pop(context, TasksSearchFilters.empty);
                            },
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
