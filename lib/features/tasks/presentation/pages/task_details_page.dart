import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/core/presentation/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';
import 'package:giroz_erp/features/tasks/domain/task_assignees.dart';
import 'package:giroz_erp/features/tasks/presentation/widgets/task_board_card.dart';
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
  static const _secondary = AppColors.secondaryBright;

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
  final List<_ActivityNote> _comments = [];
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
    final result = await FilePicker.pickFiles(type: FileType.any);
    if (result == null || result.files.isEmpty || !mounted) return;
    setState(() => _fileName = result.files.first.name);
  }

  Future<void> _pickAssignees() async {
    final l10n = AppLocalizations.of(context);
    const pool = TaskAssignees.names;
    var selected = Set<String>.from(_assignees);
    final result = await showModalBottomSheet<List<String>>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return Material(
              color: Theme.of(ctx).colorScheme.surfaceContainerLowest,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.assignUsers,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final user in pool)
                            FilterChip(
                              label: Text(TaskAssignees.label(ctx, user)),
                              selected: selected.contains(user),
                              onSelected: (v) {
                                setModal(() {
                                  if (v) {
                                    selected.add(user);
                                  } else {
                                    selected.remove(user);
                                  }
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () =>
                            Navigator.pop(ctx, selected.toList(growable: false)),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                        ),
                        child: Text(l10n.save),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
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
        _ActivityNote(author: author, text: text, at: DateTime.now()),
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

  InputDecoration _fieldDeco({
    String? hint,
    Widget? suffix,
    bool errorStyle = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
      suffixIcon: suffix,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: errorStyle
              ? AppColors.danger.withValues(alpha: 0.3)
              : scheme.outlineVariant,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: errorStyle
              ? AppColors.danger.withValues(alpha: 0.3)
              : scheme.outlineVariant,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: errorStyle ? AppColors.danger : _primary,
          width: 1.5,
        ),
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
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Text(
                    'test sub 1',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.05,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                  Text(
                    widget.task?.title ?? 'task s 1',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.05,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            _Label(l10n.titleLabel),
            const SizedBox(height: 6),
            TextFormField(
              controller: _titleCtrl,
              style: const TextStyle(fontSize: 16),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.required : null,
              decoration: _fieldDeco(),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Label(l10n.taskStatus),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _status,
                        decoration: _fieldDeco(),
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
                      _Label(l10n.taskPriority),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _priority,
                        hint: Text(l10n.chooseTaskPriority),
                        decoration: _fieldDeco(),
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
                        ],
                        onChanged: (v) => setState(() => _priority = v),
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
                      _Label(l10n.startDate),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () => _pickDate(start: true),
                        borderRadius: BorderRadius.circular(8),
                        child: InputDecorator(
                          decoration: _fieldDeco(
                            suffix: const Icon(
                              Icons.calendar_today_rounded,
                              size: 20,
                            ),
                          ),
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
                      _Label(l10n.dueDate),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () => _pickDate(start: false),
                        borderRadius: BorderRadius.circular(8),
                        child: InputDecorator(
                          decoration: _fieldDeco(
                            errorStyle: true,
                            suffix: const Icon(
                              Icons.event_busy_rounded,
                              size: 20,
                              color: AppColors.danger,
                            ),
                          ),
                          child: Text(
                            _dtFmt.format(_dueDate),
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.danger,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Label(l10n.trackTime),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 8),
                            const Icon(Icons.timer_outlined, size: 20),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _timerLabel,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            FilledButton(
                              onPressed: _toggleTimer,
                              style: FilledButton.styleFrom(
                                backgroundColor: _primary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(_tracking ? l10n.stop : l10n.start),
                            ),
                          ],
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
                      _Label(l10n.timeEstimate),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _estimateCtrl,
                        decoration: _fieldDeco(
                          hint: l10n.emptyHint,
                          suffix: IconButton(
                            onPressed: () => _estimateCtrl.clear(),
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _Label(l10n.assignedTo),
            const SizedBox(height: 6),
            InkWell(
              onTap: _pickAssignees,
              borderRadius: BorderRadius.circular(8),
              child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 72,
                    height: 32,
                    child: Stack(
                      children: [
                        for (var i = 0; i < _assignees.take(2).length; i++)
                          Positioned(
                            left: i * 20.0,
                            child: _AssigneeChip(
                              TaskAssignees.initials(_assignees[i]),
                              i.isEven
                                  ? AppColors.secondary
                                  : AppColors.secondaryBright,
                              Colors.white,
                            ),
                          ),
                        Positioned(
                          left: 40,
                          child: _AssigneeChip(
                            '+',
                            scheme.onSurfaceVariant,
                            Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _assignees.join(', '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Icon(Icons.expand_more_rounded, color: scheme.onSurfaceVariant),
                ],
              ),
            ),
            ),
            const SizedBox(height: 16),
            _Label(l10n.descriptionLabel),
            const SizedBox(height: 6),
            TextFormField(
              controller: _descCtrl,
              maxLines: 4,
              decoration: _fieldDeco(hint: l10n.addDescription),
            ),
            const SizedBox(height: 20),
            Divider(color: scheme.outlineVariant.withValues(alpha: 0.6)),
            Row(
              children: [
                _DetailTab(
                  label: l10n.subtasks,
                  badge: '$subCount',
                  selected: _tab == 0,
                  onTap: () => setState(() => _tab = 0),
                ),
                const SizedBox(width: 20),
                _DetailTab(
                  label: l10n.attachments,
                  selected: _tab == 1,
                  onTap: () => setState(() => _tab = 1),
                ),
              ],
            ),
            Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.6)),
            const SizedBox(height: 14),
            if (_tab == 0)
              ..._buildSubtasks()
            else ...[
              _Label(l10n.image),
              const SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Material(
                      color: scheme.surfaceContainerHigh,
                      child: InkWell(
                        onTap: _pickFile,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              right: BorderSide(
                                color: _primary.withValues(alpha: 0.3),
                              ),
                            ),
                          ),
                          child: Text(
                            l10n.chooseFile,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          _fileName ?? l10n.noFileChosen,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontStyle: _fileName == null
                                ? FontStyle.italic
                                : FontStyle.normal,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Icon(
                        Icons.check_circle_rounded,
                        color: _fileName == null
                            ? scheme.outlineVariant
                            : AppColors.accentGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.55),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    color: AppColors.secondary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Text(
                      l10n.activityLogs,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _LogRow(
                          letter: TaskAssignees.initials(
                            TaskAssignees.defaults.first,
                          ),
                          bg: AppColors.secondary,
                          fg: Colors.white,
                          rich: TextSpan(
                            children: [
                              TextSpan(
                                text: TaskAssignees.defaults.first,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              TextSpan(text: ' ${l10n.taskCreatedLogSuffix}'),
                            ],
                          ),
                          time: '2026-06-08 • 09:45 AM',
                        ),
                        const SizedBox(height: 12),
                        _LogRow(
                          letter: TaskAssignees.initials('Michael Chen'),
                          bg: AppColors.secondaryBright,
                          fg: Colors.white,
                          rich: TextSpan(
                            children: [
                              const TextSpan(
                                text: 'Michael Chen',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              TextSpan(text: ' ${l10n.taskStatusUpdatedTo} '),
                              TextSpan(
                                text: l10n.inProgress,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: _secondary,
                                ),
                              ),
                            ],
                          ),
                          time: 'Today • 10:20 AM',
                        ),
                        for (final note in _comments) ...[
                          const SizedBox(height: 12),
                          _LogRow(
                            letter: TaskAssignees.initials(note.author),
                            bg: AppColors.secondary,
                            fg: Colors.white,
                            rich: TextSpan(
                              children: [
                                TextSpan(
                                  text: note.author,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                TextSpan(text: ': ${note.text}'),
                              ],
                            ),
                            time: DateFormat('MMM d • hh:mm a').format(note.at),
                          ),
                        ],
                        const SizedBox(height: 16),
                        _Label(l10n.crmAddComment),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _commentCtrl,
                          maxLines: 2,
                          decoration: _fieldDeco(),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: _submitComment,
                            style: FilledButton.styleFrom(
                              backgroundColor: _secondary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                            ),
                            icon: const Icon(Icons.send_rounded, size: 18),
                            label: Text(
                              l10n.submit,
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Material(
        color: scheme.surface.withValues(alpha: 0.92),
        elevation: 12,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.onSurfaceVariant,
                      foregroundColor: scheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      l10n.close,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: scheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      l10n.saveChanges,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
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

  List<Widget> _buildSubtasks() {
    final list = widget.task?.subtasks;
    if (list == null || list.isEmpty) {
      return [
        Text(
          AppLocalizations.of(context).noSubtasks,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ];
    }
    return [
      for (var i = 0; i < list.length; i++) ...[
        if (i > 0) const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(10),
            border: Border(
              left: BorderSide(
                color: TaskBoardCard.statusColor(list[i].status),
                width: 3,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                list[i].title,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                list[i].description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    ];
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.05,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _DetailTab extends StatelessWidget {
  const _DetailTab({
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.secondary : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                letterSpacing: 0.05,
                color: selected
                    ? AppColors.secondary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AssigneeChip extends StatelessWidget {
  const _AssigneeChip(this.label, this.bg, this.fg);

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(
          color: Theme.of(context).colorScheme.surface,
          width: 2,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow({
    required this.letter,
    required this.bg,
    required this.fg,
    required this.rich,
    required this.time,
  });

  final String letter;
  final Color bg;
  final Color fg;
  final TextSpan rich;
  final String time;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Text(
              letter,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  rich,
                  style: TextStyle(fontSize: 14, color: scheme.onSurface),
                ),
                const SizedBox(height: 2),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityNote {
  const _ActivityNote({
    required this.author,
    required this.text,
    required this.at,
  });

  final String author;
  final String text;
  final DateTime at;
}



