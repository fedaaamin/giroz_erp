import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/tasks/data/models/create_task_project_request.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_projects_repository.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/tasks_projects_cubit.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_sheet_form.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_sheet_header.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<bool?> showCreateProjectSheet({
  required BuildContext context,
  TaskProject? editingProject,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider.value(
      value: context.read<TasksProjectsCubit>(),
      child: CreateProjectSheet(editingProject: editingProject),
    ),
  );
}

class CreateProjectSheet extends StatefulWidget {
  const CreateProjectSheet({super.key, this.editingProject});

  final TaskProject? editingProject;

  @override
  State<CreateProjectSheet> createState() => _CreateProjectSheetState();
}

class _CreateProjectSheetState extends State<CreateProjectSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  TaskProjectFiltersLookup? _lookup;
  Object? _lookupError;
  bool _loadingLookup = true;
  bool _submitting = false;

  String _startStatusId = '';
  String _endStatusId = '';
  final Set<String> _departmentIds = {};
  final Set<String> _statusIds = {};
  List<CreateTaskProjectNestedRequest> _subProjects = const [];

  bool get _isEditing => widget.editingProject != null;

  @override
  void initState() {
    super.initState();
    _prefillFromEditingProject();
    _loadLookup();
  }

  void _prefillFromEditingProject() {
    final project = widget.editingProject;
    if (project == null) return;

    _titleController.text = project.title;
    _descriptionController.text = project.description;
    _startStatusId = project.startStatusId == null || project.startStatusId == 0
        ? ''
        : '${project.startStatusId}';
    _endStatusId = project.endStatusId == null || project.endStatusId == 0
        ? ''
        : '${project.endStatusId}';
    _departmentIds.addAll([
      for (final id in project.departmentIds) '$id',
    ]);
    _statusIds.addAll([
      for (final id in project.statusesIds) '$id',
    ]);
    _subProjects = [
      for (final child in project.subProjects)
        if (child.title.trim().isNotEmpty)
          CreateTaskProjectNestedRequest(
            title: child.title.trim(),
            description: child.description,
            startStatusId: child.startStatusId ?? 0,
            endStatusId: child.endStatusId ?? 0,
            departmentIds: child.departmentIds,
            statusesIds: child.statusesIds,
          ),
    ];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadLookup() async {
    try {
      final lookup = await sl<TasksProjectsRepository>().getFiltersLookup();
      if (!mounted) return;
      setState(() {
        _lookup = lookup;
        _loadingLookup = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _lookupError = error;
        _loadingLookup = false;
      });
    }
  }

  void _toggle(Set<String> target, String value) {
    setState(() {
      if (target.contains(value)) {
        target.remove(value);
      } else {
        target.add(value);
      }
    });
  }

  int _parseId(String raw) {
    if (raw.isEmpty) return 0;
    return int.tryParse(raw) ?? 0;
  }

  List<int> _parseIds(Set<String> values) {
    return [
      for (final value in values)
        if (int.tryParse(value) != null) int.parse(value),
    ];
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final startStatusId = _parseId(_startStatusId);
    final endStatusId = _parseId(_endStatusId);
    final departmentIds = _parseIds(_departmentIds);
    final statusesIds = _parseIds(_statusIds);

    final editingParentId = widget.editingProject?.parentProjectId ?? 0;
    final request = CreateTaskProjectRequest(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      parentProjectId: editingParentId > 0 ? editingParentId : 0,
      startStatusId: startStatusId,
      endStatusId: endStatusId,
      departmentIds: departmentIds,
      statusesIds: statusesIds,
      subProjects: _subProjects,
    );

    setState(() => _submitting = true);
    final cubit = context.read<TasksProjectsCubit>();
    final editing = widget.editingProject;
    final ok = editing == null
        ? await cubit.createProject(request)
        : await cubit.updateProject(
            projectId: editing.id,
            request: request,
          );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (!ok) {
      final message = cubit.state.errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message ??
                (_isEditing
                    ? 'Failed to update project'
                    : 'Failed to create project'),
          ),
        ),
      );
      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final media = MediaQuery.of(context);
    final lookup = _lookup;
    final keyboard = media.viewInsets.bottom;
    final sheetHeight = (media.size.height - keyboard) * 0.92;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboard),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: isDark ? scheme.surface : Colors.white,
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
                  CreateProjectSheetHeader(
                    title: _isEditing ? l10n.editProject : l10n.createProject,
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: _loadingLookup
                        ? const Center(child: CircularProgressIndicator())
                        : _lookupError != null || lookup == null
                        ? Center(child: Text(l10n.noResults))
                        : CreateProjectSheetForm(
                            formKey: _formKey,
                            titleController: _titleController,
                            descriptionController: _descriptionController,
                            startStatusId: _startStatusId,
                            endStatusId: _endStatusId,
                            departmentIds: _departmentIds,
                            statusIds: _statusIds,
                            subProjects: _subProjects,
                            lookup: lookup,
                            submitting: _submitting,
                            onStartStatusChanged: (value) =>
                                setState(() => _startStatusId = value),
                            onEndStatusChanged: (value) =>
                                setState(() => _endStatusId = value),
                            onToggleDepartment: (value) =>
                                _toggle(_departmentIds, value),
                            onToggleStatus: (value) =>
                                _toggle(_statusIds, value),
                            onSubProjectsChanged: (items) =>
                                setState(() => _subProjects = items),
                            onSubmit: _submit,
                            showSubprojects:
                                widget.editingProject?.canAddSub ?? true,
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
}
