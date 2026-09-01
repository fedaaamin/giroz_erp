import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/domain/entities/task_assignees.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Centered "Create New Task" dialog matching the task module mock.
class CreateTaskDialog {
  CreateTaskDialog._();

  static const _assigneePool = TaskAssignees.names;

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

  InputDecoration _deco(BuildContext context, {String? hint, String? label}) {
    final scheme = Theme.of(context).colorScheme;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.secondary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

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
    final next = DateTime(date.year, date.month, date.day, time.hour, time.minute);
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
        categoryPath: _pathCtrl.text.trim().isEmpty ? null : _pathCtrl.text.trim(),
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _FieldLabel(l10n.titleLabel),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _titleCtrl,
                        decoration: _deco(
                          context,
                          hint: l10n.titleExampleHint,
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? l10n.required : null,
                      ),
                      const SizedBox(height: 16),
                      _FieldLabel(l10n.categoryPath),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _pathCtrl,
                        decoration: _deco(
                          context,
                          hint: l10n.categoryPathHint,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _FieldLabel(l10n.taskStatus),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  initialValue: _status,
                                  decoration: _deco(context),
                                  items: [
                                    DropdownMenuItem(
                                      value: 'TODO',
                                      child: Text(l10n.statusTodo),
                                    ),
                                    DropdownMenuItem(
                                      value: 'IN PROGRESS',
                                      child: Text(l10n.inProgress),
                                    ),
                                    DropdownMenuItem(
                                      value: 'PENDING',
                                      child: Text(l10n.pending),
                                    ),
                                    DropdownMenuItem(
                                      value: 'DONE',
                                      child: Text(l10n.statusDone),
                                    ),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _status = v ?? _status),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _FieldLabel(l10n.taskPriority),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  initialValue: _priority,
                                  decoration: _deco(context),
                                  items: [
                                    DropdownMenuItem(
                                      value: 'Low',
                                      child: Text(l10n.low),
                                    ),
                                    DropdownMenuItem(
                                      value: 'Medium',
                                      child: Text(l10n.medium),
                                    ),
                                    DropdownMenuItem(
                                      value: 'High',
                                      child: Text(l10n.high),
                                    ),
                                    DropdownMenuItem(
                                      value: 'Urgent',
                                      child: Text(l10n.urgent),
                                    ),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _priority = v ?? _priority),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _FieldLabel(l10n.startDate),
                                const SizedBox(height: 6),
                                InkWell(
                                  onTap: () => _pickDate(start: true),
                                  borderRadius: BorderRadius.circular(8),
                                  child: InputDecorator(
                                    decoration: _deco(context),
                                    child: Text(
                                      _dtFmt.format(_startDate),
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _FieldLabel(l10n.dueDate),
                                const SizedBox(height: 6),
                                InkWell(
                                  onTap: () => _pickDate(start: false),
                                  borderRadius: BorderRadius.circular(8),
                                  child: InputDecorator(
                                    decoration: _deco(context),
                                    child: Text(
                                      _dtFmt.format(_dueDate),
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _FieldLabel(l10n.assignedTo),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final user in CreateTaskDialog._assigneePool)
                            FilterChip(
                              label: Text(TaskAssignees.label(context, user)),
                              selected: _assignees.contains(user),
                              onSelected: (v) {
                                setState(() {
                                  if (v) {
                                    _assignees.add(user);
                                  } else if (_assignees.length > 1) {
                                    _assignees.remove(user);
                                  }
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _FieldLabel(l10n.timeEstimate),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _estimateCtrl,
                        decoration: _deco(context, hint: l10n.emptyHint),
                      ),
                      const SizedBox(height: 16),
                      _FieldLabel(l10n.descriptionLabel),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _descCtrl,
                        maxLines: 4,
                        decoration: _deco(
                          context,
                          hint: l10n.addDescription,
                        ),
                      ),
                    ],
                  ),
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

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
