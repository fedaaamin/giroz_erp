import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repo_helpers.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_attendance_filter_field_deco.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_filter_sheet_shell.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_from_to_date_fields.dart';
import 'package:giroz_erp/features/tasks/data/models/task_project_filters_lookup.dart';
import 'package:giroz_erp/features/tasks/data/models/task_status_data_filter.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/project_home/project_home_filter_chip_section.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<TaskStatusDataFilter?> showProjectHomeFilterSheet({
  required BuildContext context,
  required TaskStatusDataFilter filter,
  required TaskProjectFiltersLookup lookup,
}) {
  return showModalBottomSheet<TaskStatusDataFilter>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ProjectHomeFilterSheet(filter: filter, lookup: lookup),
  );
}

class ProjectHomeFilterSheet extends StatefulWidget {
  const ProjectHomeFilterSheet({
    super.key,
    required this.filter,
    required this.lookup,
  });

  final TaskStatusDataFilter filter;
  final TaskProjectFiltersLookup lookup;

  @override
  State<ProjectHomeFilterSheet> createState() => _ProjectHomeFilterSheetState();
}

class _ProjectHomeFilterSheetState extends State<ProjectHomeFilterSheet> {
  late Set<String> _statuses;
  late Set<String> _users;
  DateTime? _from;
  DateTime? _to;

  @override
  void initState() {
    super.initState();
    _statuses = {for (final id in widget.filter.statusSelected) '$id'};
    _users = {...widget.filter.usersSelected};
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

  void _toggle(Set<String> target, String value) {
    setState(() {
      if (target.contains(value)) {
        target.remove(value);
      } else {
        target.add(value);
      }
    });
  }

  void _apply() {
    Navigator.of(context).pop(
      widget.filter.copyWith(
        statusSelected: [
          for (final value in _statuses)
            if (int.tryParse(value) != null) int.parse(value),
        ],
        usersSelected: _users.toList(growable: false),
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

    return HrFilterSheetShell(
      title: l10n.filter,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProjectHomeFilterChipSection(
              label: l10n.taskStatuses,
              options: widget.lookup.statuses,
              selectedValues: _statuses,
              onToggle: (value) => _toggle(_statuses, value),
            ),
            const SizedBox(height: 16),
            ProjectHomeFilterChipSection(
              label: l10n.projectMembers,
              options: widget.lookup.users,
              selectedValues: _users,
              onToggle: (value) => _toggle(_users, value),
            ),
            const SizedBox(height: 16),
            HrFromToDateFields(
              fromLabel: l10n.fromDate,
              toLabel: l10n.toDate,
              fromDate: _from,
              toDate: _to,
              onPickFrom: () => _pickDate(from: true),
              onPickTo: () => _pickDate(from: false),
              decoration: hrAttendanceFilterFieldDeco(scheme, isDark),
              emptyText: l10n.selectDate,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _apply,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.secondary,
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(l10n.apply),
            ),
          ],
        ),
      ),
    );
  }
}
