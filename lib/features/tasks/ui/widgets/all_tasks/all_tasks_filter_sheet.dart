import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repo_helpers.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_attendance_filter_field_deco.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_filter_sheet_shell.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_from_to_date_fields.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/data/models/all_tasks/tasks_list_filter.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/all_tasks/all_tasks_filter_lookup_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<TasksListFilter?> showAllTasksFilterSheet({
  required BuildContext context,
  required TasksListFilter filter,
  required TaskProjectFiltersLookup lookup,
}) {
  return showHrFilterSheet<TasksListFilter>(
    context: context,
    builder: (_) => AllTasksFilterSheet(filter: filter, lookup: lookup),
  );
}

class AllTasksFilterSheet extends StatefulWidget {
  const AllTasksFilterSheet({
    super.key,
    required this.filter,
    required this.lookup,
  });

  final TasksListFilter filter;
  final TaskProjectFiltersLookup lookup;

  @override
  State<AllTasksFilterSheet> createState() => _AllTasksFilterSheetState();
}

class _AllTasksFilterSheetState extends State<AllTasksFilterSheet> {
  late final TextEditingController _searchTextController;
  String? _statusId;
  String? _userId;
  String? _priority;
  DateTime? _from;
  DateTime? _to;
  late bool _parentTasksOnly;

  @override
  void initState() {
    super.initState();
    _searchTextController = TextEditingController(text: widget.filter.searchText);
    _statusId = _nullIfEmpty(widget.filter.searchStatusId);
    _userId = _nullIfEmpty(widget.filter.searchUserId);
    _priority = _nullIfEmpty(widget.filter.searchPriority);
    _from = _parseDate(widget.filter.searchDateFrom);
    _to = _parseDate(widget.filter.searchDateTo);
    _parentTasksOnly = widget.filter.parentTasksOnly;
  }

  @override
  void dispose() {
    _searchTextController.dispose();
    super.dispose();
  }

  String? _nullIfEmpty(String raw) {
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  DateTime? _parseDate(String raw) {
    if (raw.trim().isEmpty) return null;
    return DateTime.tryParse(raw.trim());
  }

  Future<void> _pickDate({required bool from}) async {
    final initial = from ? _from : _to ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      if (from) {
        _from = picked;
      } else {
        _to = picked;
      }
    });
  }

  void _reset() {
    setState(() {
      _searchTextController.clear();
      _statusId = null;
      _userId = null;
      _priority = null;
      _from = null;
      _to = null;
      _parentTasksOnly = false;
    });
  }

  void _apply() {
    Navigator.of(context).pop(
      TasksListFilter(
        projectId: widget.filter.projectId,
        searchText: _searchTextController.text.trim(),
        searchUserId: _userId ?? '',
        searchStatusId: _statusId ?? '',
        searchPriority: _priority ?? '',
        searchDateFrom: _from == null ? '' : hrFormatDateYmd(_from!),
        searchDateTo: _to == null ? '' : hrFormatDateYmd(_to!),
        parentTasksOnly: _parentTasksOnly,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fieldDeco = hrAttendanceFilterFieldDeco(scheme, isDark);

    return HrFilterSheetShell(
      title: l10n.filter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HrFilterFieldLabel(l10n.search),
              TextField(
                controller: _searchTextController,
                textInputAction: TextInputAction.search,
                decoration: fieldDeco.copyWith(
                  hintText: l10n.searchDots,
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              AllTasksFilterLookupField(
                label: l10n.taskStatus,
                hint: l10n.selectStatus,
                clearLabel: l10n.selectStatus,
                options: widget.lookup.statuses,
                selectedValue: _statusId,
                onChanged: (value) => setState(() => _statusId = value),
                decoration: fieldDeco,
              ),
              const SizedBox(height: 14),
              AllTasksFilterLookupField(
                label: l10n.selectUser,
                hint: l10n.selectUser,
                clearLabel: l10n.selectUser,
                options: widget.lookup.users,
                selectedValue: _userId,
                onChanged: (value) => setState(() => _userId = value),
                decoration: fieldDeco,
                maxMenuHeight: 220,
              ),
              const SizedBox(height: 14),
              AllTasksFilterLookupField(
                label: l10n.priority,
                hint: l10n.selectPriority,
                clearLabel: l10n.selectPriority,
                options: widget.lookup.priorities,
                selectedValue: _priority,
                onChanged: (value) => setState(() => _priority = value),
                decoration: fieldDeco,
              ),
              const SizedBox(height: 14),
              HrFromToDateFields(
                fromLabel: l10n.fromDate,
                toLabel: l10n.toDate,
                fromDate: _from,
                toDate: _to,
                onPickFrom: () => _pickDate(from: true),
                onPickTo: () => _pickDate(from: false),
                decoration: fieldDeco,
                emptyText: l10n.selectDate,
                height: 48,
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                value: _parentTasksOnly,
                onChanged: (value) {
                  setState(() => _parentTasksOnly = value ?? false);
                },
                title: Text(l10n.mainTasksOnly),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 20),
              HrFilterSheetActions(
                leftLabel: l10n.reset,
                rightLabel: l10n.apply,
                onLeft: _reset,
                onRight: _apply,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
