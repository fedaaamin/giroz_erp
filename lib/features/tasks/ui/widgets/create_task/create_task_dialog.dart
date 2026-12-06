import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/update_task_request.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task/create_task_form.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task/create_task_sheet_actions.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/create_task/create_task_subtasks_input.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_sheet_header.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class CreateTaskDialog {
  CreateTaskDialog._();

  /// Project-scoped create — returns POST body for `/api/tasks` or with-subs.
  ///
  /// [projectStatusIds] limits status dropdown to statuses on that project.
  /// [allowNestedSubtasks] shows subtask icon/list for main-task create.
  static Future<UpdateTaskRequest?> showForProject(
    BuildContext context, {
    required int projectId,
    required TaskProjectFiltersLookup lookup,
    List<int> projectStatusIds = const [],
    int? defaultStatusId,
    int? parentTaskId,
    bool allowNestedSubtasks = true,
    UpdateTaskRequest? initial,
  }) {
    return showModalBottomSheet<UpdateTaskRequest>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CreateTaskSheetBody(
        projectId: projectId,
        lookup: lookup,
        projectStatusIds: projectStatusIds,
        defaultStatusId: defaultStatusId,
        parentTaskId: parentTaskId,
        allowNestedSubtasks:
            allowNestedSubtasks && (parentTaskId == null || parentTaskId == 0),
        initial: initial,
      ),
    );
  }
}

class _CreateTaskSheetBody extends StatefulWidget {
  const _CreateTaskSheetBody({
    required this.projectId,
    this.lookup = const TaskProjectFiltersLookup(),
    this.projectStatusIds = const [],
    this.defaultStatusId,
    this.parentTaskId,
    this.allowNestedSubtasks = false,
    this.initial,
  });

  final int projectId;
  final TaskProjectFiltersLookup lookup;
  final List<int> projectStatusIds;
  final int? defaultStatusId;
  final int? parentTaskId;
  final bool allowNestedSubtasks;
  final UpdateTaskRequest? initial;

  @override
  State<_CreateTaskSheetBody> createState() => _CreateTaskSheetBodyState();
}

class _CreateTaskSheetBodyState extends State<_CreateTaskSheetBody> {
  static final _dateFmt = DateFormat('EEE, MMM d, yyyy');
  static final _timeFmt = DateFormat('hh:mm a');

  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _pathCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _estimateCtrl = TextEditingController();

  late String _status;
  late String _priority;
  late DateTime _startDate;
  late DateTime _dueDate;
  final Set<String> _assignees = {};
  List<UpdateSubTaskRequest> _subTasks = const [];

  List<TaskProjectLookupOption> get _projectStatusOptions {
    final all = widget.lookup.statuses;
    if (widget.projectStatusIds.isEmpty) return const [];
    final allowed = {for (final id in widget.projectStatusIds) '$id'};
    return [
      for (final status in all)
        if (allowed.contains(status.value)) status,
    ];
  }

  String _initialProjectStatus() {
    final options = _projectStatusOptions;
    if (options.isEmpty) return '';
    final initialStatusId = widget.initial?.statusId;
    if (initialStatusId != null && initialStatusId != 0) {
      final match = options.where(
        (option) => option.value == '$initialStatusId',
      );
      if (match.isNotEmpty) return match.first.value;
    }
    final defaultId = widget.defaultStatusId;
    if (defaultId != null && defaultId != 0) {
      final match = options.where((option) => option.value == '$defaultId');
      if (match.isNotEmpty) return match.first.value;
    }
    return options.first.value;
  }

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    final now = DateTime.now();
    _startDate = initial?.startDate ?? DateTime(now.year, now.month, now.day);
    _dueDate = initial?.dueDate ?? _startDate.add(const Duration(days: 1));
    _titleCtrl.text = initial?.title ?? '';
    _descCtrl.text = initial?.description ?? '';
    final estimate = initial?.timeEstimate ?? 0;
    _estimateCtrl.text = estimate > 0 ? '$estimate' : '';
    _assignees.addAll(initial?.assigneeUserIds ?? const []);
    _subTasks = List<UpdateSubTaskRequest>.of(initial?.subTasks ?? const []);
    _status = _initialProjectStatus();
    if (initial != null && initial.priority != 0) {
      _priority = '${initial.priority}';
    } else {
      _priority = widget.lookup.priorities.isEmpty
          ? '1'
          : widget.lookup.priorities
                .firstWhere(
                  (priority) =>
                      priority.text.toLowerCase().contains('medium'),
                  orElse: () => widget.lookup.priorities.first,
                )
                .value;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _pathCtrl.dispose();
    _descCtrl.dispose();
    _estimateCtrl.dispose();
    super.dispose();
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
    Navigator.pop(
      context,
      UpdateTaskRequest(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        type: 0,
        priority: int.tryParse(_priority) ?? 0,
        startDate: _startDate,
        dueDate: _dueDate,
        timeEstimate: int.tryParse(_estimateCtrl.text.trim()) ?? 0,
        projectId: widget.projectId,
        parentTaskId: widget.parentTaskId,
        statusId: int.tryParse(_status) ?? 0,
        assigneeUserIds: _assignees.toList(growable: false),
        subTasks: _subTasks,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final sheetHeight = (media.size.height - keyboard) * 0.92;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboard),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: isDark ? scheme.surface : const Color(0xFFF7FAFF),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: sheetHeight,
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CreateProjectSheetHeader(title: l10n.createNewTask),
                  const SizedBox(height: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CreateTaskForm(
                            formKey: _formKey,
                            titleCtrl: _titleCtrl,
                            pathCtrl: _pathCtrl,
                            descCtrl: _descCtrl,
                            estimateCtrl: _estimateCtrl,
                            status: _status,
                            priority: _priority,
                            startDateText: _dateFmt.format(_startDate),
                            startTimeText: _timeFmt.format(_startDate),
                            dueDateText: _dateFmt.format(_dueDate),
                            dueTimeText: _timeFmt.format(_dueDate),
                            assignees: _assignees,
                            statusOptions: _projectStatusOptions,
                            priorityOptions: widget.lookup.priorities,
                            userOptions: widget.lookup.users,
                            onStatus: (value) =>
                                setState(() => _status = value),
                            onPriority: (value) =>
                                setState(() => _priority = value),
                            onPickStart: () => _pickDate(start: true),
                            onPickDue: () => _pickDate(start: false),
                            onAssignee: (user, selected) {
                              setState(() {
                                if (selected) {
                                  _assignees.add(user);
                                } else {
                                  _assignees.remove(user);
                                }
                              });
                            },
                          ),
                          if (widget.allowNestedSubtasks) ...[
                            const SizedBox(height: 14),
                            CreateTaskSubtasksInput(
                              subTasks: _subTasks,
                              projectId: widget.projectId,
                              lookup: widget.lookup,
                              projectStatusIds: widget.projectStatusIds,
                              defaultStatusId: widget.defaultStatusId,
                              onChanged: (items) =>
                                  setState(() => _subTasks = items),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  CreateTaskSheetActions(
                    cancelLabel: l10n.cancel,
                    submitLabel: l10n.createTask,
                    onCancel: () => Navigator.pop(context),
                    onSubmit: _create,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
