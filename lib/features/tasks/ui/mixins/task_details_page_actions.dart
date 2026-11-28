import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/task_activity_log.dart';
import 'package:giroz_erp/features/tasks/data/models/task_assignees.dart';
import 'package:giroz_erp/features/tasks/data/models/task_attachment.dart';
import 'package:giroz_erp/features/tasks/data/models/task_comment.dart';
import 'package:giroz_erp/features/tasks/data/models/task_comment_reply.dart';
import 'package:giroz_erp/features/tasks/data/models/task_dashboard_widget_item.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/data/models/update_task_request.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_projects_repository.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/task_details_cubit.dart';
import 'package:giroz_erp/features/tasks/logic/task_timer_sync.dart';
import 'package:giroz_erp/features/tasks/logic/task_timer_tracker.dart';
import 'package:giroz_erp/features/tasks/ui/screens/task_details_page.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task_dialog.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/activity_note.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/assign_users_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_note_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_reply_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

mixin TaskDetailsPageActions on State<TaskDetailsShell> {
  TextEditingController get titleCtrl;
  TextEditingController get descCtrl;
  TextEditingController get estimateCtrl;
  GlobalKey<FormState> get formKey;

  String get status;
  set status(String value);
  String? get priority;
  set priority(String? value);
  int get statusId;
  set statusId(int value);
  int get priorityId;
  set priorityId(int value);
  int get taskType;
  set taskType(int value);
  int? get parentTaskId;
  set parentTaskId(int? value);
  int get projectId;
  set projectId(int value);
  DateTime get startDate;
  set startDate(DateTime value);
  DateTime get dueDate;
  set dueDate(DateTime value);
  List<String> get assignees;
  set assignees(List<String> value);
  List<String> get assigneeUserIds;
  set assigneeUserIds(List<String> value);
  List<TaskAttachment> get attachments;
  set attachments(List<TaskAttachment> value);
  List<TaskActivityLog> get activityLogs;
  set activityLogs(List<TaskActivityLog> value);
  List<ActivityNote> get comments;
  bool get tracking;
  set tracking(bool value);
  Duration get elapsed;
  set elapsed(Duration value);
  bool get loadFromApi;
  bool get isSaving;
  set isSaving(bool value);
  bool get isEditing;
  set isEditing(bool value);

  /// Latest bound task (API or seed).
  BoardTask? get detailsSourceTask;

  TaskProjectFiltersLookup get detailsLookup;

  void applySavedDetail(TaskDashboardWidgetItem detail);
  void rebindFromDetail(TaskDashboardWidgetItem detail);
  void appendLocalSubtask(TaskSubItem item);
  void rememberSavedTask(BoardTask task);

  String get timerLabel {
    final tracker = sl<TaskTimerTracker>();
    if (tracker.isTracking(widget.taskId)) {
      return TaskTimerTracker.formatElapsed(
        tracker.elapsedFor(widget.taskId),
      );
    }
    return TaskTimerTracker.formatElapsed(elapsed);
  }

  Future<void> toggleTimer() async {
    final tracker = sl<TaskTimerTracker>();
    if (tracker.isTracking(widget.taskId)) {
      final result = await stopTaskTimerAndSync();
      if (!mounted) return;
      setState(() {
        tracking = false;
        elapsed = result?.totalElapsed ?? elapsed;
      });
      final error = result?.errorMessage;
      if (error != null && error.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      }
      return;
    }
    tracker.start(
      taskId: widget.taskId,
      baseElapsed: elapsed,
      taskTitle: titleCtrl.text.trim(),
    );
    setState(() => tracking = true);
  }

  Future<void> pickDate({required bool start}) async {
    final initial = start ? startDate : dueDate;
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
        startDate = next;
      } else {
        dueDate = next;
      }
    });
  }

  TaskBoardStatus get statusEnum {
    final lower = status.toLowerCase();
    if (lower.contains('complete') ||
        lower.contains('done') ||
        lower.contains('closed') ||
        lower.contains('cancel')) {
      return TaskBoardStatus.complete;
    }
    if (lower.contains('progress') || lower.contains('active')) {
      return TaskBoardStatus.inProgress;
    }
    if (lower.contains('pending') || lower.contains('hold')) {
      return TaskBoardStatus.pending;
    }
    return TaskBoardStatus.todo;
  }

  BoardTask builtTask({String? id, String? title}) {
    final source = detailsSourceTask;
    return BoardTask(
      id: id ?? widget.taskId,
      title: title ?? titleCtrl.text.trim(),
      description: descCtrl.text.trim(),
      status: statusEnum,
      dueDate: DateFormat('dd-MM-yyyy').format(dueDate),
      dueAt: dueDate,
      startDate: DateFormat('dd-MM-yyyy').format(startDate),
      startAt: startDate,
      priority: priority ?? source?.priority,
      progress: source?.progress,
      assignees: List.of(assignees),
      subtasks: source?.subtasks ?? const [],
      projectId: source?.projectId,
      statusBackGroundColor: source?.statusBackGroundColor ?? '',
      statusFontColor: source?.statusFontColor ?? '',
      statusName: status.trim().isNotEmpty
          ? status.trim()
          : (source?.statusName ?? ''),
      subTaskCount: source?.subTaskCount ?? 0,
    );
  }

  void popResult(TaskDetailsResult result) {
    Navigator.of(context).pop(result);
  }

  Future<void> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final taskId = int.tryParse(widget.taskId);
    if (!loadFromApi || taskId == null) {
      final task = builtTask();
      rememberSavedTask(task);
      setState(() => isEditing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).changesSaved)),
      );
      return;
    }

    setState(() => isSaving = true);
    try {
      final cubit = context.read<TaskDetailsCubit>();
      var updated = await cubit.updateTask(
        taskId: taskId,
        request: UpdateTaskRequest(
          title: titleCtrl.text.trim(),
          description: descCtrl.text.trim(),
          type: taskType,
          priority: priorityId,
          startDate: startDate,
          dueDate: dueDate,
          timeEstimate: int.tryParse(estimateCtrl.text.trim()) ?? 0,
          projectId: projectId,
          parentTaskId: (parentTaskId == null || parentTaskId == 0)
              ? null
              : parentTaskId,
          statusId: statusId,
          assigneeUserIds: List.of(assigneeUserIds),
        ),
      );
      if (!mounted) return;
      if (updated.id == 0) {
        await cubit.load(taskId);
        if (!mounted) return;
        updated = cubit.state.detail ?? updated;
      }
      if (updated.id != 0) {
        applySavedDetail(updated);
        rememberSavedTask(updated.toBoardTask());
      } else {
        rememberSavedTask(builtTask());
        setState(() {
          isSaving = false;
          isEditing = false;
        });
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).changesSaved)),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update task')),
      );
    }
  }

  Future<void> confirmDelete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteTask),
        content: Text(l10n.deleteTaskConfirm(titleCtrl.text.trim())),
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
    if (ok != true || !mounted) return;

    final taskId = int.tryParse(widget.taskId);
    if (loadFromApi && taskId != null) {
      try {
        await context.read<TaskDetailsCubit>().deleteTask(taskId);
        if (!mounted) return;
        popResult(const TaskDetailsResult(TaskDetailsAction.deleted));
      } on ApiException catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete task')),
        );
      }
      return;
    }

    popResult(const TaskDetailsResult(TaskDetailsAction.deleted));
  }

  Future<void> onMenu(String value) async {
    final l10n = AppLocalizations.of(context);
    switch (value) {
      case 'Duplicate':
        popResult(
          TaskDetailsResult(
            TaskDetailsAction.duplicated,
            task: builtTask(
              id: 'dup${DateTime.now().millisecondsSinceEpoch}',
              title: '${titleCtrl.text.trim()} (${l10n.duplicate})',
            ),
          ),
        );
      case 'Archive':
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.archive),
            content: Text(l10n.archiveTaskConfirm(titleCtrl.text.trim())),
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
          popResult(const TaskDetailsResult(TaskDetailsAction.archived));
        }
      case 'Delete':
        await confirmDelete();
    }
  }

  Future<void> pickFile() async {
    final picked = await FilePicker.pickFile(type: FileType.any);
    if (picked == null || !mounted) return;
    final name = picked.name.trim();
    if (name.isEmpty) return;

    final taskId = int.tryParse(widget.taskId) ?? 0;
    if (widget.loadFromApi && taskId > 0) {
      late final List<int> bytes;
      try {
        bytes = await picked.readAsBytes();
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not read selected file')),
        );
        return;
      }
      if (bytes.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not read selected file')),
        );
        return;
      }
      if (!mounted) return;
      final cubit = context.read<TaskDetailsCubit>();
      try {
        await cubit.uploadAttachment(
          taskId: taskId,
          fileName: name,
          bytes: bytes,
        );
        if (!mounted) return;
        final detail = cubit.state.detail;
        if (detail == null) return;
        setState(() {
          attachments = List<TaskAttachment>.of(detail.attachments);
          activityLogs = List<TaskActivityLog>.of(detail.activityLogs);
        });
      } on ApiException catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to upload attachment')),
        );
      }
      return;
    }

    setState(() {
      attachments = [
        ...attachments,
        TaskAttachment(
          id: DateTime.now().millisecondsSinceEpoch,
          fileName: name,
        ),
      ];
    });
  }

  Future<void> pickAssignees() async {
    if (loadFromApi) {
      await context.read<TaskDetailsCubit>().loadLookup();
      if (!mounted) return;
    }
    final users = detailsLookup.users;
    final initial = users.isEmpty
        ? assignees
        : (assigneeUserIds.isNotEmpty ? assigneeUserIds : assignees);
    final result = await AssignUsersSheet.show(
      context,
      initial: initial,
      users: users,
      readOnly: !isEditing,
    );
    if (result == null || !mounted || !isEditing) return;
    setState(() {
      if (users.isEmpty) {
        assignees = result;
        return;
      }
      assigneeUserIds = result;
      final nameById = {
        for (final user in users)
          user.value: user.text.isEmpty ? user.value : user.text,
      };
      assignees = [
        for (final id in result)
          if ((nameById[id] ?? '').trim().isNotEmpty) nameById[id]!,
      ];
    });
  }

  Future<void> addNote() async {
    final text = await TaskNoteSheet.show(context);
    if (text == null || text.trim().isEmpty || !mounted) return;
    final author = assignees.isNotEmpty
        ? assignees.first
        : TaskAssignees.defaults.first;
    setState(() {
      comments.insert(
        0,
        ActivityNote(author: author, text: text.trim(), at: DateTime.now()),
      );
    });
  }

  Future<void> addApiComment() async {
    final taskId = int.tryParse(widget.taskId);
    if (taskId == null) return;
    final text = await TaskNoteSheet.show(context);
    if (text == null || text.trim().isEmpty || !mounted) return;
    final l10n = AppLocalizations.of(context);
    try {
      await context.read<TaskDetailsCubit>().addComment(
        taskId: taskId,
        commentText: text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.crmCommentAdded)),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric)),
      );
    }
  }

  Future<void> editApiComment(TaskComment comment) async {
    final taskId = int.tryParse(widget.taskId);
    if (taskId == null) return;
    final text = await TaskNoteSheet.show(
      context,
      initialText: comment.commentText,
    );
    if (text == null || text.trim().isEmpty || !mounted) return;
    await _runCommentMutation(
      () => context.read<TaskDetailsCubit>().updateComment(
        taskId: taskId,
        commentId: comment.id,
        commentText: text.trim(),
      ),
    );
  }

  Future<void> deleteApiComment(TaskComment comment) async {
    final taskId = int.tryParse(widget.taskId);
    if (taskId == null) return;
    final confirmed = await _confirmDeleteComment(comment.commentText);
    if (confirmed != true || !mounted) return;
    await _runCommentMutation(
      () => context.read<TaskDetailsCubit>().deleteComment(
        taskId: taskId,
        commentId: comment.id,
      ),
    );
  }

  Future<void> addApiReply(TaskComment comment) async {
    final taskId = int.tryParse(widget.taskId);
    if (taskId == null) return;
    final text = await TaskReplySheet.show(
      context,
      parentCommentText: comment.commentText,
    );
    if (text == null || text.trim().isEmpty || !mounted) return;
    final l10n = AppLocalizations.of(context);
    try {
      await context.read<TaskDetailsCubit>().addCommentReply(
        taskId: taskId,
        commentId: comment.id,
        replyText: text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.postReply)),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric)),
      );
    }
  }

  Future<void> editApiReply(TaskCommentReply reply) async {
    final taskId = int.tryParse(widget.taskId);
    if (taskId == null) return;
    final text = await TaskReplySheet.show(
      context,
      initialText: reply.replyText,
    );
    if (text == null || text.trim().isEmpty || !mounted) return;
    await _runCommentMutation(
      () => context.read<TaskDetailsCubit>().updateCommentReply(
        taskId: taskId,
        replyId: reply.id,
        replyText: text.trim(),
      ),
    );
  }

  Future<void> deleteApiReply(TaskCommentReply reply) async {
    final taskId = int.tryParse(widget.taskId);
    if (taskId == null) return;
    final confirmed = await _confirmDeleteComment(reply.replyText);
    if (confirmed != true || !mounted) return;
    await _runCommentMutation(
      () => context.read<TaskDetailsCubit>().deleteCommentReply(
        taskId: taskId,
        replyId: reply.id,
      ),
    );
  }

  Future<bool?> _confirmDeleteComment(String preview) async {
    final l10n = AppLocalizations.of(context);
    final short = preview.length > 80 ? '${preview.substring(0, 80)}…' : preview;
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.crmDeleteNoteTitle),
        content: Text(l10n.crmDeleteNoteBody(short)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  Future<void> _runCommentMutation(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    try {
      await action();
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric)),
      );
    }
  }

  Future<void> editNote(int index) async {
    if (index < 0 || index >= comments.length) return;
    final current = comments[index];
    final text = await TaskNoteSheet.show(context, initialText: current.text);
    if (text == null || text.trim().isEmpty || !mounted) return;
    setState(() {
      comments[index] = ActivityNote(
        author: current.author,
        text: text.trim(),
        at: current.at,
      );
    });
  }

  void deleteNote(int index) {
    if (index < 0 || index >= comments.length) return;
    setState(() => comments.removeAt(index));
  }

  void deleteFile(int index) {
    if (index < 0 || index >= attachments.length) return;
    setState(() {
      final next = List<TaskAttachment>.of(attachments)..removeAt(index);
      attachments = next;
    });
  }

  Future<void> addSubtask() async {
    final parentId = int.tryParse(widget.taskId);
    final l10n = AppLocalizations.of(context);

    if (loadFromApi && parentId != null && projectId != 0) {
      final cubit = context.read<TaskDetailsCubit>();
      await cubit.loadLookup();
      if (!mounted) return;
      var projectStatusIds = const <int>[];
      int? defaultStatusId;
      try {
        final project =
            await sl<TasksProjectsRepository>().getProject(projectId);
        projectStatusIds = project.statusesIds;
        defaultStatusId = project.startStatusId;
      } catch (_) {}
      if (!mounted) return;
      final request = await CreateTaskDialog.showForProject(
        context,
        projectId: projectId,
        lookup: cubit.state.lookup,
        projectStatusIds: projectStatusIds,
        defaultStatusId: defaultStatusId,
        parentTaskId: parentId,
      );
      if (request == null || !mounted) return;
      try {
        await cubit.createSubtask(
          parentTaskId: parentId,
          request: request,
        );
        if (!mounted) return;
        final detail = cubit.state.detail;
        if (detail != null) rebindFromDetail(detail);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.createTask)),
        );
      } on ApiException catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to create task')),
        );
      }
      return;
    }

    final created = await CreateTaskDialog.show(context);
    if (created == null || !mounted) return;
    appendLocalSubtask(
      TaskSubItem(
        id: created.id,
        title: created.title,
        description: created.description,
        status: created.status,
        priority: created.priority ?? 'Medium',
        date: created.dueDate,
      ),
    );
  }
}
