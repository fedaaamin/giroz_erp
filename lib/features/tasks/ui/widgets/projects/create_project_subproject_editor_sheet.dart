import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/create_task_project_request.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_multi_option_dropdown.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_option_dropdown.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/projects/create_project_text_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<CreateTaskProjectNestedRequest?> showCreateProjectSubprojectEditor({
  required BuildContext context,
  required TaskProjectFiltersLookup lookup,
  CreateTaskProjectNestedRequest? initial,
}) {
  return showModalBottomSheet<CreateTaskProjectNestedRequest>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => CreateProjectSubprojectEditorSheet(
      lookup: lookup,
      initial: initial,
    ),
  );
}

class CreateProjectSubprojectEditorSheet extends StatefulWidget {
  const CreateProjectSubprojectEditorSheet({
    super.key,
    required this.lookup,
    this.initial,
  });

  final TaskProjectFiltersLookup lookup;
  final CreateTaskProjectNestedRequest? initial;

  @override
  State<CreateProjectSubprojectEditorSheet> createState() =>
      _CreateProjectSubprojectEditorSheetState();
}

class _CreateProjectSubprojectEditorSheetState
    extends State<CreateProjectSubprojectEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  String _startStatusId = '';
  String _endStatusId = '';
  final Set<String> _departmentIds = {};
  final Set<String> _statusIds = {};

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _titleController = TextEditingController(text: initial?.title ?? '');
    _descriptionController = TextEditingController(
      text: initial?.description ?? '',
    );
    if (initial != null) {
      _startStatusId = initial.startStatusId == 0
          ? ''
          : '${initial.startStatusId}';
      _endStatusId = initial.endStatusId == 0 ? '' : '${initial.endStatusId}';
      _departmentIds.addAll([
        for (final id in initial.departmentIds) '$id',
      ]);
      _statusIds.addAll([
        for (final id in initial.statusesIds) '$id',
      ]);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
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

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.of(context).pop(
      CreateTaskProjectNestedRequest(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        startStatusId: _parseId(_startStatusId),
        endStatusId: _parseId(_endStatusId),
        departmentIds: _parseIds(_departmentIds),
        statusesIds: _parseIds(_statusIds),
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
    final sheetHeight = (media.size.height - keyboard) * 0.88;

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
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: scheme.outlineVariant,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.subprojects,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: ListView(
                        children: [
                          CreateProjectTextField(
                            label: l10n.titleLabel,
                            controller: _titleController,
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return l10n.requiredField;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          CreateProjectTextField(
                            label: l10n.description,
                            controller: _descriptionController,
                            maxLines: 3,
                            textInputAction: TextInputAction.newline,
                          ),
                          const SizedBox(height: 14),
                          CreateProjectOptionDropdown(
                            label: l10n.startStatus,
                            options: widget.lookup.statuses,
                            value: _startStatusId,
                            noneLabel: l10n.noneSelected,
                            onChanged: (value) =>
                                setState(() => _startStatusId = value),
                          ),
                          const SizedBox(height: 14),
                          CreateProjectOptionDropdown(
                            label: l10n.endStatus,
                            options: widget.lookup.statuses,
                            value: _endStatusId,
                            noneLabel: l10n.noneSelected,
                            onChanged: (value) =>
                                setState(() => _endStatusId = value),
                          ),
                          const SizedBox(height: 14),
                          CreateProjectMultiOptionDropdown(
                            label: l10n.department,
                            options: widget.lookup.departments,
                            selectedValues: _departmentIds,
                            noneLabel: l10n.noneSelected,
                            onToggle: (value) => _toggle(_departmentIds, value),
                          ),
                          const SizedBox(height: 14),
                          CreateProjectMultiOptionDropdown(
                            label: l10n.taskStatuses,
                            options: widget.lookup.statuses,
                            selectedValues: _statusIds,
                            noneLabel: l10n.noneSelected,
                            onToggle: (value) => _toggle(_statusIds, value),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: Text(l10n.save),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
