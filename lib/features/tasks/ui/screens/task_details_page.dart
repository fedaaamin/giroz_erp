import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/tasks/data/models/common/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_activity_log.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_attachment.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_comment.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widget_item.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/task_details/task_details_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/task_details/task_details_state.dart';
import 'package:giroz_erp/features/tasks/logic/services/task_timer_tracker.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_details_page_actions.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/activity_note.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_color_parse.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_details_app_bar_actions.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_details_bottom_bar.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_details_page_form.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/board/task_board_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

enum TaskDetailsAction { saved, deleted, duplicated, archived }

class TaskDetailsResult {
  const TaskDetailsResult(this.action, {this.task});

  final TaskDetailsAction action;
  final BoardTask? task;
}

class TaskDetailsPage extends StatelessWidget {
  const TaskDetailsPage({
    super.key,
    required this.taskId,
    this.task,
    this.startInEditMode = false,
  });

  final String taskId;
  final BoardTask? task;
  final bool startInEditMode;

  @override
  Widget build(BuildContext context) {
    final numericId = int.tryParse(taskId);
    return BlocProvider(
      create: (_) {
        final cubit = sl<TaskDetailsCubit>();
        if (numericId != null) cubit.load(numericId);
        return cubit;
      },
      child: TaskDetailsShell(
        taskId: taskId,
        initialTask: task,
        loadFromApi: numericId != null,
        startInEditMode: startInEditMode,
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
    this.startInEditMode = false,
  });

  final String taskId;
  final BoardTask? initialTask;
  final bool loadFromApi;
  final bool startInEditMode;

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
  int _statusId = 0;
  int _priorityId = 0;
  int _taskType = 0;
  int? _parentTaskId;
  int _projectId = 0;
  late DateTime _startDate;
  late DateTime _dueDate;
  late List<String> _assignees;
  List<String> _assigneeUserIds = [];
  List<TaskAttachment> _attachments = [];
  List<TaskActivityLog> _activityLogs = [];
  final List<ActivityNote> _comments = [];
  int _tab = 0;
  bool _tracking = false;
  bool _isEditing = false;
  bool _isSaving = false;
  Duration _elapsed = Duration.zero;
  BoardTask? _boundTask;
  BoardTask? _savedTaskForPop;
  bool _didBindApiTask = false;
  bool _pendingStartEdit = false;

  @override
  BoardTask? get detailsSourceTask => _boundTask ?? widget.initialTask;

  @override
  TaskProjectFiltersLookup get detailsLookup {
    try {
      return context.read<TaskDetailsCubit>().state.lookup;
    } catch (_) {
      return const TaskProjectFiltersLookup();
    }
  }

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
  int get statusId => _statusId;

  @override
  set statusId(int value) => _statusId = value;

  @override
  int get priorityId => _priorityId;

  @override
  set priorityId(int value) => _priorityId = value;

  @override
  int get taskType => _taskType;

  @override
  set taskType(int value) => _taskType = value;

  @override
  int? get parentTaskId => _parentTaskId;

  @override
  set parentTaskId(int? value) => _parentTaskId = value;

  @override
  int get projectId => _projectId;

  @override
  set projectId(int value) => _projectId = value;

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
  List<String> get assigneeUserIds => _assigneeUserIds;

  @override
  set assigneeUserIds(List<String> value) => _assigneeUserIds = value;

  @override
  bool get loadFromApi => widget.loadFromApi;

  @override
  bool get isSaving => _isSaving;

  @override
  set isSaving(bool value) => _isSaving = value;

  @override
  bool get isEditing => _isEditing;

  @override
  set isEditing(bool value) => _isEditing = value;

  @override
  void applySavedDetail(TaskDashboardWidgetItem detail) {
    _bindFromDetail(detail);
    setState(() {
      _isSaving = false;
      _isEditing = false;
    });
  }

  @override
  void rebindFromDetail(TaskDashboardWidgetItem detail) {
    _bindFromDetail(detail);
    setState(() {});
  }

  @override
  void appendLocalSubtask(TaskSubItem item) {
    final source = detailsSourceTask;
    if (source == null) return;
    final nextSubtasks = [...source.subtasks, item];
    setState(() {
      _boundTask = source.copyWith(
        subtasks: nextSubtasks,
        subTaskCount: nextSubtasks.length,
      );
    });
  }

  @override
  void rememberSavedTask(BoardTask task) {
    _savedTaskForPop = task;
  }

  void _leaveDetails() {
    final saved = _savedTaskForPop;
    if (saved != null) {
      Navigator.of(
        context,
      ).pop(TaskDetailsResult(TaskDetailsAction.saved, task: saved));
      return;
    }
    Navigator.of(context).pop();
  }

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
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController();
    _descCtrl = TextEditingController();
    _estimateCtrl = TextEditingController();
    _bindFromTask(widget.initialTask);
    _pendingStartEdit = widget.startInEditMode;
    sl<TaskTimerTracker>().addListener(_onTrackerTick);
    if (!widget.loadFromApi && _pendingStartEdit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _enterEditMode();
      });
    }
  }

  void _onTrackerTick() {
    if (!mounted) return;
    final tracker = sl<TaskTimerTracker>();
    if (!tracker.isTracking(widget.taskId)) {
      if (_tracking) setState(() => _tracking = false);
      return;
    }
    setState(() {
      _tracking = true;
      _elapsed = tracker.elapsedFor(widget.taskId);
    });
  }

  void _syncTimerFromTracker() {
    final tracker = sl<TaskTimerTracker>();
    if (!tracker.isTracking(widget.taskId)) {
      _tracking = false;
      return;
    }
    _tracking = true;
    _elapsed = tracker.elapsedFor(widget.taskId);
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
    _statusId = detail?.statusId ?? 0;
    _priorityId = detail?.priority ?? 0;
    _taskType = detail?.type ?? 0;
    final rawParentId = detail?.parentTaskId ?? 0;
    _parentTaskId = rawParentId == 0 ? null : rawParentId;
    _projectId = detail?.projectId ?? t?.projectId ?? 0;
    _dueDate =
        detail?.dueDate ??
        t?.dueAt ??
        t?.calendarDay ??
        DateTime.now().add(const Duration(days: 1));
    _startDate =
        detail?.startDate ?? _dueDate.subtract(const Duration(days: 1));
    _assignees = List.of(t?.assignees ?? const <String>[]);
    _assigneeUserIds = List.of(detail?.assigneeUserIds ?? const []);
    final estimate = detail?.timeEstimate ?? 0;
    _estimateCtrl.text = estimate > 0 ? '$estimate' : '';
    final tracked = detail?.trackedTime ?? 0;
    _elapsed = Duration(seconds: tracked);
    _syncTimerFromTracker();
    if (detail != null) {
      _attachments = List<TaskAttachment>.of(detail.attachments);
      _activityLogs = List<TaskActivityLog>.of(detail.activityLogs);
    }
  }

  void _bindFromDetail(TaskDashboardWidgetItem detail) {
    final mapped = detail.toBoardTask();
    final prior = _boundTask ?? widget.initialTask;
    final keptTitle = mapped.projectTitle.trim().isNotEmpty
        ? mapped.projectTitle
        : (prior?.projectTitle ?? '');
    _bindFromTask(mapped.copyWith(projectTitle: keptTitle), detail: detail);
    _didBindApiTask = true;
  }

  @override
  void dispose() {
    sl<TaskTimerTracker>().removeListener(_onTrackerTick);
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _estimateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<TaskDetailsCubit, TaskDetailsState>(
      builder: (context, state) {
        if (!widget.loadFromApi) {
          return _scaffold(
            context: context,
            l10n: l10n,
            task: detailsSourceTask,
            lookup: state.lookup,
            apiComments: state.comments,
            canAddSub: detailsSourceTask?.canAddSub ?? true,
          );
        }
        final showInitialLoader =
            (state.isLoading ||
                state.status == TaskDetailsLoadStatus.initial) &&
            state.detail == null;
        if (showInitialLoader) {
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
          if (_pendingStartEdit) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _enterEditMode();
            });
          }
        }
        final task = detailsSourceTask ?? state.task;
        return _scaffold(
          context: context,
          l10n: l10n,
          task: task,
          lookup: state.lookup,
          apiComments: state.comments,
          canAddSub: state.detail?.canAddSub ?? task?.canAddSub ?? true,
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
            onPressed: _leaveDetails,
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
        body: RefreshIndicator(
          onRefresh: _refreshDetails,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 80),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              if (numericId != null)
                Center(
                  child: FilledButton(
                    onPressed: () {
                      _didBindApiTask = false;
                      context.read<TaskDetailsCubit>().load(numericId);
                    },
                    child: Text(l10n.retry),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _refreshDetails() async {
    if (!widget.loadFromApi) return;
    final numericId = int.tryParse(widget.taskId);
    if (numericId == null) return;
    await context.read<TaskDetailsCubit>().load(numericId);
    if (!mounted) return;
    final detail = context.read<TaskDetailsCubit>().state.detail;
    if (detail == null) return;
    setState(() {
      _didBindApiTask = true;
      _bindFromDetail(detail);
    });
  }

  Future<void> _enterEditMode() async {
    if (_isEditing) {
      _pendingStartEdit = false;
      return;
    }
    _pendingStartEdit = false;
    await context.read<TaskDetailsCubit>().loadLookup();
    if (!mounted) return;
    setState(() => _isEditing = true);
  }

  Future<void> _toggleEditing() async {
    if (_isEditing) {
      setState(() => _isEditing = false);
      return;
    }
    await _enterEditMode();
  }

  Widget _scaffold({
    required BuildContext context,
    required AppLocalizations l10n,
    required BoardTask? task,
    TaskProjectFiltersLookup lookup = const TaskProjectFiltersLookup(),
    List<TaskComment> apiComments = const [],
    bool canAddSub = true,
  }) {
    final statusColor = parseTaskApiColor(
      task?.statusBackGroundColor ?? '',
      fallback: task == null
          ? _primary
          : TaskBoardCard.statusColor(task.status),
    );
    return PopScope(
      canPop: _savedTaskForPop == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _leaveDetails();
      },
      child: AppScaffoldBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: statusColor,
            foregroundColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            leading: IconButton(
              onPressed: _leaveDetails,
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
                onEdit: _toggleEditing,
                onDelete: confirmDelete,
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _refreshDetails,
            child: Form(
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
                apiComments: apiComments,
                comments: _comments,
                activityLogs: _activityLogs,
                tab: _tab,
                tracking: _tracking,
                timerLabel: timerLabel,
                isEditing: _isEditing,
                lookup: lookup,
                statusId: _statusId == 0 ? null : '$_statusId',
                priorityValue: '$_priorityId',
                onStatusChanged: (option) {
                  setState(() {
                    _status = option.text.isEmpty ? option.value : option.text;
                    _statusId = int.tryParse(option.value) ?? 0;
                  });
                },
                onPriorityChanged: (option) {
                  setState(() {
                    _priority = option.text.isEmpty
                        ? option.value
                        : option.text;
                    _priorityId = int.tryParse(option.value) ?? 0;
                  });
                },
                onPickStart: () => pickDate(start: true),
                onPickDue: () => pickDate(start: false),
                onToggleTimer: toggleTimer,
                onPickAssignees: pickAssignees,
                onPickFile: pickFile,
                onTabChanged: (v) => setState(() => _tab = v),
                onAddNote: addNote,
                onAddComment: addApiComment,
                onEditComment: editApiComment,
                onDeleteComment: deleteApiComment,
                onAddReply: addApiReply,
                onEditReply: editApiReply,
                onDeleteReply: deleteApiReply,
                onAddSubtask: addSubtask,
              onEditNote: editNote,
              onDeleteNote: deleteNote,
              onDeleteFile: deleteFile,
              canAddSub: canAddSub,
            ),
          ),
        ),
        bottomNavigationBar: TaskDetailsBottomBar(
            isEditing: _isEditing,
            isSaving: _isSaving,
            onClose: () => setState(() => _isEditing = false),
            onSave: () {
              save();
            },
          ),
        ),
      ),
    );
  }
}
