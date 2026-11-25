import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/task_assignees.dart';
import 'package:giroz_erp/features/tasks/data/models/task_activity_log.dart';
import 'package:giroz_erp/features/tasks/data/models/task_attachment.dart';
import 'package:giroz_erp/features/tasks/data/models/task_dashboard_widget_item.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/task_details_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/task_details_state.dart';
import 'package:giroz_erp/features/tasks/ui/mixins/task_details_page_actions.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/activity_note.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_color_parse.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_details_app_bar_actions.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_details_bottom_bar.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_details_page_form.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

enum TaskDetailsAction { saved, deleted, duplicated, archived }

class TaskDetailsResult {
  const TaskDetailsResult(this.action, {this.task});

  final TaskDetailsAction action;
  final BoardTask? task;
}

class TaskDetailsPage extends StatelessWidget {
  const TaskDetailsPage({super.key, required this.taskId, this.task});

  final String taskId;
  final BoardTask? task;

  @override
  Widget build(BuildContext context) {
    final numericId = int.tryParse(taskId);
    if (numericId == null) {
      return TaskDetailsShell(taskId: taskId, initialTask: task);
    }

    return BlocProvider(
      create: (_) => sl<TaskDetailsCubit>()..load(numericId),
      child: TaskDetailsShell(
        taskId: taskId,
        initialTask: task,
        loadFromApi: true,
      ),
    );
  }
}

class TaskDetailsShell extends StatefulWidget {
  const TaskDetailsShell({
    super.key,
    required this.taskId,
    this.initialTask,
    this.loadFromApi = false,
  });

  final String taskId;
  final BoardTask? initialTask;
  final bool loadFromApi;

  @override
  State<TaskDetailsShell> createState() => _TaskDetailsShellState();
}

class _TaskDetailsShellState extends State<TaskDetailsShell>
    with TaskDetailsPageActions {
  static const _primary = AppColors.secondary;
  static final _dtFmt = DateFormat('MM/dd/yyyy hh:mm a');

  @override
  final formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _estimateCtrl;

  late String _status;
  String? _priority;
  late DateTime _startDate;
  late DateTime _dueDate;
  late List<String> _assignees;
  List<TaskAttachment> _attachments = [];
  List<TaskActivityLog> _activityLogs = [];
  final List<ActivityNote> _comments = [];
  int _tab = 0;
  bool _tracking = false;
  bool _isEditing = false;
  Duration _elapsed = Duration.zero;
  Timer? _timer;
  BoardTask? _boundTask;
  bool _didBindApiTask = false;

  @override
  BoardTask? get detailsSourceTask =>
      _boundTask ?? widget.initialTask;

  @override
  TextEditingController get titleCtrl => _titleCtrl;

  @override
  TextEditingController get descCtrl => _descCtrl;

  @override
  TextEditingController get estimateCtrl => _estimateCtrl;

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
  List<TaskAttachment> get attachments => _attachments;

  @override
  set attachments(List<TaskAttachment> value) => _attachments = value;

  @override
  List<TaskActivityLog> get activityLogs => _activityLogs;

  @override
  set activityLogs(List<TaskActivityLog> value) => _activityLogs = value;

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
    _titleCtrl = TextEditingController();
    _descCtrl = TextEditingController();
    _estimateCtrl = TextEditingController();
    _bindFromTask(widget.initialTask);
  }

  void _bindFromTask(BoardTask? task, {TaskDashboardWidgetItem? detail}) {
    final t = task;
    _boundTask = t;
    _titleCtrl.text = t?.title ?? '';
    _descCtrl.text = t?.description ?? '';
    // Keep API StatusName / PriorityName as returned by GET /api/tasks/{id}.
    if (detail != null && detail.statusName.trim().isNotEmpty) {
      _status = detail.statusName.trim();
    } else if (t?.statusName.trim().isNotEmpty == true) {
      _status = t!.statusName.trim();
    } else {
      _status = switch (t?.status) {
        TaskBoardStatus.todo => 'TODO',
        TaskBoardStatus.pending => 'PENDING',
        TaskBoardStatus.complete => 'DONE',
        _ => 'IN PROGRESS',
      };
    }
    if (detail != null && detail.priorityName.trim().isNotEmpty) {
      _priority = detail.priorityName.trim();
    } else if (t?.priority != null && t!.priority!.trim().isNotEmpty) {
      _priority = t.priority!.trim();
    } else {
      _priority = null;
    }
    _dueDate =
        detail?.dueDate ??
        t?.dueAt ??
        t?.calendarDay ??
        DateTime.now().add(const Duration(days: 1));
    _startDate = detail?.startDate ?? _dueDate.subtract(const Duration(days: 1));
    _assignees = List.of(t?.assignees ?? TaskAssignees.defaults);
    final estimate = detail?.timeEstimate ?? 0;
    _estimateCtrl.text = estimate > 0 ? '$estimate' : '';
    final tracked = detail?.trackedTime ?? 0;
    _elapsed = Duration(minutes: tracked);
    if (detail != null) {
      _attachments = List<TaskAttachment>.of(detail.attachments);
      _activityLogs = List<TaskActivityLog>.of(detail.activityLogs);
    }
  }

  void _bindFromDetail(TaskDashboardWidgetItem detail) {
    _bindFromTask(detail.toBoardTask(), detail: detail);
    _didBindApiTask = true;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _estimateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (!widget.loadFromApi) {
      return _scaffold(
        context: context,
        l10n: l10n,
        task: detailsSourceTask,
      );
    }

    return BlocBuilder<TaskDetailsCubit, TaskDetailsState>(
      builder: (context, state) {
        if (state.isLoading || state.status == TaskDetailsLoadStatus.initial) {
          return _loadingScaffold(l10n);
        }
        if (state.hasError && state.detail == null) {
          return _errorScaffold(
            context: context,
            l10n: l10n,
            message: state.errorMessage ?? l10n.errorGeneric,
          );
        }
        if (state.isSuccess && state.detail != null && !_didBindApiTask) {
          _bindFromDetail(state.detail!);
        }
        return _scaffold(
          context: context,
          l10n: l10n,
          task: state.task ?? detailsSourceTask,
        );
      },
    );
  }

  Widget _loadingScaffold(AppLocalizations l10n) {
    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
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
        ),
        body: const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _errorScaffold({
    required BuildContext context,
    required AppLocalizations l10n,
    required String message,
  }) {
    final numericId = int.tryParse(widget.taskId);
    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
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
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                if (numericId != null)
                  FilledButton(
                    onPressed: () {
                      _didBindApiTask = false;
                      context.read<TaskDetailsCubit>().load(numericId);
                    },
                    child: Text(l10n.retry),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _scaffold({
    required BuildContext context,
    required AppLocalizations l10n,
    required BoardTask? task,
  }) {
    final subCount = task?.subtasksCount ?? 0;
    final statusColor = parseTaskApiColor(
      task?.statusBackGroundColor ?? '',
      fallback: task == null
          ? _primary
          : TaskBoardCard.statusColor(task.status),
    );
    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: statusColor,
          foregroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          ),
          title: Text(
            l10n.taskDetails,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          titleSpacing: 0,
          actions: [
            TaskDetailsAppBarActions(
              isEditing: _isEditing,
              foregroundColor: Colors.white,
              onEdit: () => setState(() => _isEditing = !_isEditing),
              onDelete: confirmDelete,
              onMenu: onMenu,
            ),
          ],
        ),
        body: Form(
          key: formKey,
          child: TaskDetailsPageForm(
            task: task,
            titleCtrl: _titleCtrl,
            descCtrl: _descCtrl,
            estimateCtrl: _estimateCtrl,
            status: _status,
            priority: _priority,
            startLabel: _dtFmt.format(_startDate),
            dueLabel: _dtFmt.format(_dueDate),
            assignees: _assignees,
            attachments: _attachments,
            comments: _comments,
            activityLogs: _activityLogs,
            tab: _tab,
            tracking: _tracking,
            timerLabel: timerLabel,
            subCount: subCount,
            isEditing: _isEditing,
            onStatusChanged: (v) => setState(() => _status = v),
            onPriorityChanged: (v) => setState(() => _priority = v),
            onPickStart: () => pickDate(start: true),
            onPickDue: () => pickDate(start: false),
            onToggleTimer: toggleTimer,
            onPickAssignees: pickAssignees,
            onPickFile: pickFile,
            onTabChanged: (v) => setState(() => _tab = v),
            onAddNote: addNote,
            onEditNote: editNote,
            onDeleteNote: deleteNote,
            onDeleteFile: deleteFile,
          ),
        ),
        bottomNavigationBar: TaskDetailsBottomBar(
          isEditing: _isEditing,
          onClose: () => setState(() => _isEditing = false),
          onSave: save,
        ),
      ),
    );
  }
}
