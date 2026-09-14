import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/domain/entities/task_assignees.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/activity_note.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/assign_users_sheet.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_activity_panel.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_assignees_field.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_attachments_picker.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_date_range_row.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_detail_tab.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_details_bottom_bar.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_details_breadcrumb.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_field_decoration.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_field_label.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_status_priority_row.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_subtasks_section.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/details/task_time_tracking_row.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

enum TaskDetailsAction { saved, deleted, duplicated, archived }

class TaskDetailsResult {
  const TaskDetailsResult(this.action, {this.task});

  final TaskDetailsAction action;
  final BoardTask? task;
}

class TaskDetailsPage extends StatefulWidget {
  const TaskDetailsPage({
    super.key,
    required this.taskId,
    this.task,
  });

  final String taskId;
  final BoardTask? task;

  @override
  State<TaskDetailsPage> createState() => _TaskDetailsPageState();
}

class _TaskDetailsPageState extends State<TaskDetailsPage> {
  static const _primary = AppColors.secondary;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _estimateCtrl;
  late final TextEditingController _commentCtrl;

  late String _status;
  String? _priority;
  late DateTime _startDate;
  late DateTime _dueDate;
  late List<String> _assignees;
  String? _fileName;
  final List<ActivityNote> _comments = [];
  int _tab = 1; // Attachments active per mock
  bool _tracking = false;
  Duration _elapsed = const Duration(hours: 0, minutes: 42, seconds: 15);
  Timer? _timer;

  static final _dtFmt = DateFormat('MM/dd/yyyy hh:mm a');

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _descCtrl = TextEditingController(text: t?.description ?? '');
    _estimateCtrl = TextEditingController();
    _commentCtrl = TextEditingController();
    _status = switch (t?.status) {
      TaskBoardStatus.todo => 'TODO',
      TaskBoardStatus.pending => 'PENDING',
      TaskBoardStatus.complete => 'DONE',
      _ => 'IN PROGRESS',
    };
    _priority = t?.priority == 'Urgent' ? 'High' : t?.priority;
    _dueDate = t?.dueAt ?? t?.calendarDay ?? DateTime.now().add(const Duration(days: 1));
    _startDate = _dueDate.subtract(const Duration(days: 1));
    _assignees = List.of(t?.assignees ?? TaskAssignees.defaults);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _estimateCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  String get _timerLabel {
    final h = _elapsed.inHours.toString().padLeft(2, '0');
    final m = (_elapsed.inMinutes % 60).toString().padLeft(2, '0');
    final s = (_elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void _toggleTimer() {
    if (_tracking) {
      _timer?.cancel();
      setState(() => _tracking = false);
      return;
    }
    setState(() => _tracking = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsed += const Duration(seconds: 1));
    });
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
      } else {
        _dueDate = next;
      }
    });
  }

  TaskBoardStatus get _statusEnum => switch (_status) {
        'TODO' => TaskBoardStatus.todo,
        'PENDING' => TaskBoardStatus.pending,
        'DONE' => TaskBoardStatus.complete,
        _ => TaskBoardStatus.inProgress,
      };

  BoardTask _builtTask({String? id, String? title}) {
    final source = widget.task;
    return BoardTask(
      id: id ?? widget.taskId,
      title: title ?? _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      status: _statusEnum,
      dueDate: DateFormat('dd-MM-yyyy').format(_dueDate),
      dueAt: _dueDate,
      priority: _priority ?? source?.priority,
      progress: source?.progress,
      assignees: List.of(_assignees),
      subtasks: source?.subtasks ?? const [],
    );
  }

  void _pop(TaskDetailsResult result) {
    Navigator.of(context).pop(result);
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _pop(TaskDetailsResult(TaskDetailsAction.saved, task: _builtTask()));
  }

  Future<void> _onMenu(String value) async {
    final l10n = AppLocalizations.of(context);
    switch (value) {
      case 'Duplicate':
        _pop(
          TaskDetailsResult(
            TaskDetailsAction.duplicated,
            task: _builtTask(
              id: 'dup${DateTime.now().millisecondsSinceEpoch}',
              title: '${_titleCtrl.text.trim()} (${l10n.duplicate})',
            ),
          ),
        );
      case 'Archive':
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.archive),
            content: Text(l10n.archiveTaskConfirm(_titleCtrl.text.trim())),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.archive),
              ),
            ],
          ),
        );
        if (ok == true && mounted) {
          _pop(const TaskDetailsResult(TaskDetailsAction.archived));
        }
      case 'Delete':
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.deleteTask),
            content: Text(l10n.deleteTaskConfirm(_titleCtrl.text.trim())),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
                child: Text(l10n.delete),
              ),
            ],
          ),
        );
        if (ok == true && mounted) {
          _pop(const TaskDetailsResult(TaskDetailsAction.deleted));
        }
    }
  }

  Future<void> _pickFile() async {
    final files = await FilePicker.pickFiles(type: FileType.any);
    if (files.isEmpty || !mounted) return;
    setState(() => _fileName = files.first.name);
  }

  Future<void> _pickAssignees() async {
    final result = await AssignUsersSheet.show(
      context,
      initial: _assignees,
    );
    if (result == null || !mounted) return;
    setState(() => _assignees = result);
  }

  void _submitComment() {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    final author = _assignees.isNotEmpty
        ? _assignees.first
        : TaskAssignees.defaults.first;
    setState(() {
      _comments.insert(
        0,
        ActivityNote(author: author, text: text, at: DateTime.now()),
      );
      _commentCtrl.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).commentSubmitted),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final subCount = widget.task?.subtasks.length ?? 3;

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded, color: _primary),
          ),
          title: Text(
            l10n.taskDetails,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: _primary,
            ),
          ),
          titleSpacing: 0,
          actions: [
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert_rounded, color: scheme.onSurfaceVariant),
              onSelected: _onMenu,
              itemBuilder: (_) => [
                PopupMenuItem(value: 'Duplicate', child: Text(l10n.duplicate)),
                PopupMenuItem(value: 'Archive', child: Text(l10n.archive)),
                PopupMenuItem(value: 'Delete', child: Text(l10n.delete)),
              ],
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
            children: [
              TaskDetailsBreadcrumb(
                parentLabel: 'test sub 1',
                taskTitle: widget.task?.title ?? 'task s 1',
              ),
              TaskFieldLabel(l10n.titleLabel),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleCtrl,
                style: const TextStyle(fontSize: 16),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.required : null,
                decoration: taskFieldDecoration(context),
              ),
              const SizedBox(height: 20),
              TaskStatusPriorityRow(
                status: _status,
                priority: _priority,
                onStatusChanged: (v) => setState(() => _status = v),
                onPriorityChanged: (v) => setState(() => _priority = v),
              ),
              const SizedBox(height: 16),
              TaskDateRangeRow(
                startLabel: _dtFmt.format(_startDate),
                dueLabel: _dtFmt.format(_dueDate),
                onPickStart: () => _pickDate(start: true),
                onPickDue: () => _pickDate(start: false),
              ),
              const SizedBox(height: 16),
              TaskTimeTrackingRow(
                timerLabel: _timerLabel,
                tracking: _tracking,
                onToggleTimer: _toggleTimer,
                estimateController: _estimateCtrl,
              ),
              const SizedBox(height: 16),
              TaskAssigneesField(
                assignees: _assignees,
                onTap: _pickAssignees,
              ),
              const SizedBox(height: 16),
              TaskFieldLabel(l10n.descriptionLabel),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                decoration: taskFieldDecoration(context, hint: l10n.addDescription),
              ),
              const SizedBox(height: 20),
              Divider(color: scheme.outlineVariant.withValues(alpha: 0.6)),
              Row(
                children: [
                  TaskDetailTab(
                    label: l10n.subtasks,
                    badge: '$subCount',
                    selected: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                  const SizedBox(width: 20),
                  TaskDetailTab(
                    label: l10n.attachments,
                    selected: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                ],
              ),
              Divider(
                height: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 14),
              if (_tab == 0)
                TaskSubtasksSection(subtasks: widget.task?.subtasks)
              else
                TaskAttachmentsPicker(
                  fileName: _fileName,
                  onPickFile: _pickFile,
                ),
              const SizedBox(height: 24),
              TaskActivityPanel(
                comments: _comments,
                commentController: _commentCtrl,
                onSubmitComment: _submitComment,
              ),
            ],
          ),
        ),
        bottomNavigationBar: TaskDetailsBottomBar(
          onClose: () => Navigator.of(context).pop(),
          onSave: _save,
        ),
      ),
    );
  }
}
