import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/task_assignees.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task_form.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Centered "Create New Task" dialog matching the task module mock.
class CreateTaskDialog {
  CreateTaskDialog._();

  static const assigneePool = TaskAssignees.names;

  static Future<BoardTask?> show(BuildContext context) {
    return showDialog<BoardTask>(
      context: context,
      barrierDismissible: true,
      builder: (_) => const _CreateTaskDialogBody(),
    );
  }
}

class _CreateTaskDialogBody extends StatefulWidget {
  const _CreateTaskDialogBody();

  @override
  State<_CreateTaskDialogBody> createState() => _CreateTaskDialogBodyState();
}

class _CreateTaskDialogBodyState extends State<_CreateTaskDialogBody> {
  static final _dtFmt = DateFormat('MM/dd/yyyy hh:mm a');
  static final _dueFmt = DateFormat('dd-MM-yyyy');

  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _pathCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _estimateCtrl = TextEditingController();

  String _status = 'TODO';
  String _priority = 'Medium';
  late DateTime _startDate;
  late DateTime _dueDate;
  final Set<String> _assignees = {TaskAssignees.defaults.first};

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day);
    _dueDate = _startDate.add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _pathCtrl.dispose();
    _descCtrl.dispose();
    _estimateCtrl.dispose();
    super.dispose();
  }

  TaskBoardStatus get _statusEnum => switch (_status) {
    'TODO' => TaskBoardStatus.todo,
    'PENDING' => TaskBoardStatus.pending,
    'DONE' => TaskBoardStatus.complete,
    _ => TaskBoardStatus.inProgress,
  };

  Future<void> _pickDate({required bool start}) async {
    final initial = start ? _startDate : _dueDate;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    final next = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (start) {
        _startDate = next;
        if (!_dueDate.isAfter(_startDate)) {
          _dueDate = _startDate.add(const Duration(hours: 1));
        }
      } else {
        _dueDate = next;
      }
    });
  }

  void _create() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_assignees.isEmpty) return;

    final l10n = AppLocalizations.of(context);
    var description = _descCtrl.text.trim();
    final estimate = _estimateCtrl.text.trim();
    if (estimate.isNotEmpty) {
      final prefix = '${l10n.timeEstimate}: $estimate';
      description = description.isEmpty ? prefix : '$prefix\n$description';
    }

    Navigator.pop(
      context,
      BoardTask(
        id: 'pt${DateTime.now().millisecondsSinceEpoch}',
        title: _titleCtrl.text.trim(),
        description: description.isEmpty ? l10n.newTask : description,
        status: _statusEnum,
        dueDate: _dueFmt.format(_dueDate),
        dueAt: _dueDate,
        priority: _priority,
        assignees: _assignees.toList(growable: false),
        categoryPath: _pathCtrl.text.trim().isEmpty
            ? null
            : _pathCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: isDark ? scheme.surfaceContainerHigh : scheme.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 640),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.createNewTask,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: CreateTaskForm(
                  formKey: _formKey,
                  titleCtrl: _titleCtrl,
                  pathCtrl: _pathCtrl,
                  descCtrl: _descCtrl,
                  estimateCtrl: _estimateCtrl,
                  status: _status,
                  priority: _priority,
                  startLabel: _dtFmt.format(_startDate),
                  dueLabel: _dtFmt.format(_dueDate),
                  assignees: _assignees,
                  assigneePool: CreateTaskDialog.assigneePool,
                  onStatus: (v) => setState(() => _status = v),
                  onPriority: (v) => setState(() => _priority = v),
                  onPickStart: () => _pickDate(start: true),
                  onPickDue: () => _pickDate(start: false),
                  onAssignee: (user, selected) {
                    setState(() {
                      if (selected) {
                        _assignees.add(user);
                      } else if (_assignees.length > 1) {
                        _assignees.remove(user);
                      }
                    });
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                      side: BorderSide(color: scheme.outlineVariant),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: _create,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(l10n.createTask),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
