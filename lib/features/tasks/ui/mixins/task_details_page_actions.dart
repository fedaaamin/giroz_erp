import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/task_activity_log.dart';
import 'package:giroz_erp/features/tasks/data/models/task_assignees.dart';
import 'package:giroz_erp/features/tasks/data/models/task_attachment.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/task_details_cubit.dart';
import 'package:giroz_erp/features/tasks/ui/screens/task_details_page.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/activity_note.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/assign_users_sheet.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/task_note_sheet.dart';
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
  DateTime get startDate;
  set startDate(DateTime value);
  DateTime get dueDate;
  set dueDate(DateTime value);
  List<String> get assignees;
  set assignees(List<String> value);
  List<TaskAttachment> get attachments;
  set attachments(List<TaskAttachment> value);
  List<TaskActivityLog> get activityLogs;
  set activityLogs(List<TaskActivityLog> value);
  List<ActivityNote> get comments;
  bool get tracking;
  set tracking(bool value);
  Duration get elapsed;
  set elapsed(Duration value);
  Timer? get timer;
  set timer(Timer? value);

  /// Latest bound task (API or seed).
  BoardTask? get detailsSourceTask;

  String get timerLabel {
    final h = elapsed.inHours.toString().padLeft(2, '0');
    final m = (elapsed.inMinutes % 60).toString().padLeft(2, '0');
    final s = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void toggleTimer() {
    if (tracking) {
      timer?.cancel();
      setState(() => tracking = false);
      return;
    }
    setState(() => tracking = true);
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => elapsed += const Duration(seconds: 1));
    });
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

  void save() {
    if (!(formKey.currentState?.validate() ?? false)) return;
    popResult(TaskDetailsResult(TaskDetailsAction.saved, task: builtTask()));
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
    if (ok == true && mounted) {
      popResult(const TaskDetailsResult(TaskDetailsAction.deleted));
    }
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
    final result = await AssignUsersSheet.show(context, initial: assignees);
    if (result == null || !mounted) return;
    setState(() => assignees = result);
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
}
