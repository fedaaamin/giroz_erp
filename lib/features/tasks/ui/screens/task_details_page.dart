import 'dart:async';

import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/task_assignees.dart';
import 'package:giroz_erp/features/tasks/ui/mixins/task_details_page_actions.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/activity_note.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_details_bottom_bar.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_details_page_form.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

enum TaskDetailsAction { saved, deleted, duplicated, archived }

class TaskDetailsResult {
  const TaskDetailsResult(this.action, {this.task});

  final TaskDetailsAction action;
  final BoardTask? task;
}

class TaskDetailsPage extends StatefulWidget {
  const TaskDetailsPage({super.key, required this.taskId, this.task});

  final String taskId;
  final BoardTask? task;

  @override
  State<TaskDetailsPage> createState() => _TaskDetailsPageState();
}

class _TaskDetailsPageState extends State<TaskDetailsPage>
    with TaskDetailsPageActions {
  static const _primary = AppColors.secondary;
  static final _dtFmt = DateFormat('MM/dd/yyyy hh:mm a');

  @override
  final formKey = GlobalKey<FormState>();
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
  int _tab = 1;
  bool _tracking = false;
  Duration _elapsed = const Duration(hours: 0, minutes: 42, seconds: 15);
  Timer? _timer;

  @override
  TextEditingController get titleCtrl => _titleCtrl;

  @override
  TextEditingController get descCtrl => _descCtrl;

  @override
  TextEditingController get estimateCtrl => _estimateCtrl;

  @override
  TextEditingController get commentCtrl => _commentCtrl;

  @override
  String get status => _status;

  @override
  set status(String value) => _status = value;

  @override
  String? get priority => _priority;

  @override
  set priority(String? value) => _priority = value;

  @override
  DateTime get startDate => _startDate;

  @override
  set startDate(DateTime value) => _startDate = value;

  @override
  DateTime get dueDate => _dueDate;

  @override
  set dueDate(DateTime value) => _dueDate = value;

  @override
  List<String> get assignees => _assignees;

  @override
  set assignees(List<String> value) => _assignees = value;

  @override
  String? get fileName => _fileName;

  @override
  set fileName(String? value) => _fileName = value;

  @override
  List<ActivityNote> get comments => _comments;

  @override
  bool get tracking => _tracking;

  @override
  set tracking(bool value) => _tracking = value;

  @override
  Duration get elapsed => _elapsed;

  @override
  set elapsed(Duration value) => _elapsed = value;

  @override
  Timer? get timer => _timer;

  @override
  set timer(Timer? value) => _timer = value;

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
    _dueDate =
        t?.dueAt ??
        t?.calendarDay ??
        DateTime.now().add(const Duration(days: 1));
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
              icon: Icon(
                Icons.more_vert_rounded,
                color: scheme.onSurfaceVariant,
              ),
              onSelected: onMenu,
              itemBuilder: (_) => [
                PopupMenuItem(value: 'Duplicate', child: Text(l10n.duplicate)),
                PopupMenuItem(value: 'Archive', child: Text(l10n.archive)),
                PopupMenuItem(value: 'Delete', child: Text(l10n.delete)),
              ],
            ),
          ],
        ),
        body: Form(
          key: formKey,
          child: TaskDetailsPageForm(
            task: widget.task,
            titleCtrl: _titleCtrl,
            descCtrl: _descCtrl,
            estimateCtrl: _estimateCtrl,
            commentCtrl: _commentCtrl,
            status: _status,
            priority: _priority,
            startLabel: _dtFmt.format(_startDate),
            dueLabel: _dtFmt.format(_dueDate),
            assignees: _assignees,
            fileName: _fileName,
            comments: _comments,
            tab: _tab,
            tracking: _tracking,
            timerLabel: timerLabel,
            subCount: subCount,
            onStatusChanged: (v) => setState(() => _status = v),
            onPriorityChanged: (v) => setState(() => _priority = v),
            onPickStart: () => pickDate(start: true),
            onPickDue: () => pickDate(start: false),
            onToggleTimer: toggleTimer,
            onPickAssignees: pickAssignees,
            onPickFile: pickFile,
            onTabChanged: (v) => setState(() => _tab = v),
            onSubmitComment: submitComment,
          ),
        ),
        bottomNavigationBar: TaskDetailsBottomBar(
          onClose: () => Navigator.of(context).pop(),
          onSave: save,
        ),
      ),
    );
  }
}
