import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/board_task.dart';
import 'package:giroz_erp/features/tasks/data/models/task_assignees.dart';
import 'package:giroz_erp/features/tasks/ui/screens/task_details_page.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/activity_note.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/details/assign_users_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

mixin TaskDetailsPageActions on State<TaskDetailsPage> {
  TextEditingController get titleCtrl;
  TextEditingController get descCtrl;
  TextEditingController get estimateCtrl;
  TextEditingController get commentCtrl;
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
  String? get fileName;
  set fileName(String? value);
  List<ActivityNote> get comments;
  bool get tracking;
  set tracking(bool value);
  Duration get elapsed;
  set elapsed(Duration value);
  Timer? get timer;
  set timer(Timer? value);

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

  TaskBoardStatus get statusEnum => switch (status) {
    'TODO' => TaskBoardStatus.todo,
    'PENDING' => TaskBoardStatus.pending,
    'DONE' => TaskBoardStatus.complete,
    _ => TaskBoardStatus.inProgress,
  };

  BoardTask builtTask({String? id, String? title}) {
    final source = widget.task;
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
    );
  }

  void popResult(TaskDetailsResult result) {
    Navigator.of(context).pop(result);
  }

  void save() {
    if (!(formKey.currentState?.validate() ?? false)) return;
    popResult(TaskDetailsResult(TaskDetailsAction.saved, task: builtTask()));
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
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger,
                ),
                child: Text(l10n.delete),
              ),
            ],
          ),
        );
        if (ok == true && mounted) {
          popResult(const TaskDetailsResult(TaskDetailsAction.deleted));
        }
    }
  }

  Future<void> pickFile() async {
    final files = await FilePicker.pickFiles(type: FileType.any);
    if (files.isEmpty || !mounted) return;
    setState(() => fileName = files.first.name);
  }

  Future<void> pickAssignees() async {
    final result = await AssignUsersSheet.show(context, initial: assignees);
    if (result == null || !mounted) return;
    setState(() => assignees = result);
  }

  void submitComment() {
    final text = commentCtrl.text.trim();
    if (text.isEmpty) return;
    final author = assignees.isNotEmpty
        ? assignees.first
        : TaskAssignees.defaults.first;
    setState(() {
      comments.insert(
        0,
        ActivityNote(author: author, text: text, at: DateTime.now()),
      );
      commentCtrl.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).commentSubmitted),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
