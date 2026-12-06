import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repo_helpers.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_attendance_filter_field_deco.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_filter_sheet_shell.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_from_to_date_fields.dart';
import 'package:giroz_erp/features/tasks/data/models/projects/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_status_data_filter.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/all_tasks/all_tasks_filter_lookup_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<TaskStatusDataFilter?> showProjectHomeFilterSheet({
  required BuildContext context,
  required TaskStatusDataFilter filter,
  required TaskProjectFiltersLookup lookup,
  String? title,
  bool showStatuses = true,
  bool showUsers = true,
}) {
  return showHrFilterSheet<TaskStatusDataFilter>(
    context: context,
    builder: (_) => ProjectHomeFilterSheet(
      filter: filter,
      lookup: lookup,
      title: title,
      showStatuses: showStatuses,
      showUsers: showUsers,
    ),
  );
}

class ProjectHomeFilterSheet extends StatefulWidget {
  const ProjectHomeFilterSheet({
    super.key,
    required this.filter,
    required this.lookup,
    this.title,
    this.showStatuses = true,
    this.showUsers = true,
  });

  final TaskStatusDataFilter filter;
  final TaskProjectFiltersLookup lookup;
  final String? title;
  final bool showStatuses;
  final bool showUsers;

  @override
  State<ProjectHomeFilterSheet> createState() => _ProjectHomeFilterSheetState();
}

class _ProjectHomeFilterSheetState extends State<ProjectHomeFilterSheet> {
  String? _statusId;
  String? _userId;
  DateTime? _from;
  DateTime? _to;

  @override
  void initState() {
    super.initState();
    _statusId = widget.filter.statusSelected.isEmpty
        ? null
        : '${widget.filter.statusSelected.first}';
    _userId = widget.filter.usersSelected.isEmpty
        ? null
        : widget.filter.usersSelected.first;
    _from = _parseDate(widget.filter.fromDate);
    _to = _parseDate(widget.filter.toDate);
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
      _statusId = null;
      _userId = null;
      _from = null;
      _to = null;
    });
  }

  void _apply() {
    final statusId = int.tryParse(_statusId ?? '');
    Navigator.of(context).pop(
      widget.filter.copyWith(
        statusSelected: statusId == null ? const <int>[] : [statusId],
        usersSelected: _userId == null || _userId!.trim().isEmpty
            ? const <String>[]
            : [_userId!.trim()],
        fromDate: _from == null ? '' : hrFormatDateYmd(_from!),
        toDate: _to == null ? '' : hrFormatDateYmd(_to!),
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
      title: widget.title ?? l10n.filter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.showStatuses) ...[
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
              ],
              if (widget.showUsers) ...[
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
              ],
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
