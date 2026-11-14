import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/attendance_filter_lookups.dart';
import 'package:giroz_erp/features/hr/data/models/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr/ui/widgets/attendance/hr_attendance_filter_date_fields.dart';
import 'package:giroz_erp/features/hr/ui/widgets/attendance/hr_attendance_filter_dropdown_field.dart';
import 'package:giroz_erp/features/hr/ui/widgets/attendance/hr_attendance_filter_field_deco.dart';
import 'package:giroz_erp/features/hr/ui/widgets/attendance/hr_attendance_filter_result.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

export 'package:giroz_erp/features/hr/ui/widgets/attendance/hr_attendance_filter_result.dart';

class HrAttendanceFilterSheet extends StatefulWidget {
  const HrAttendanceFilterSheet({
    super.key,
    required this.lookups,
    this.lookupsLoading = false,
    this.departmentId,
    this.employeeId,
    this.fromDate,
    this.toDate,
  });

  final AttendanceFilterLookups lookups;
  final bool lookupsLoading;
  final int? departmentId;
  final String? employeeId;
  final DateTime? fromDate;
  final DateTime? toDate;

  @override
  State<HrAttendanceFilterSheet> createState() =>
      _HrAttendanceFilterSheetState();
}

class _HrAttendanceFilterSheetState extends State<HrAttendanceFilterSheet> {
  int? _departmentId;
  String? _employeeId;
  DateTime? _from;
  DateTime? _to;

  @override
  void initState() {
    super.initState();
    _departmentId = _safeDepartmentId(widget.lookups, widget.departmentId);
    _employeeId = _safeEmployeeId(widget.lookups, widget.employeeId);
    _from = widget.fromDate;
    _to = widget.toDate;
  }

  Future<void> _pickDate({required bool from}) async {
    final initial = from ? _from : _to ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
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

  List<HrDashboardEmployeeLookup> get _employees {
    final selectedDepartmentName = _departmentName(
      widget.lookups,
      _departmentId,
    );
    if (selectedDepartmentName == null || selectedDepartmentName.isEmpty) {
      return widget.lookups.employees;
    }
    return [
      for (final employee in widget.lookups.employees)
        if (employee.departmentName == selectedDepartmentName) employee,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFmt = DateFormat('yyyy-MM-dd');
    final fieldDeco = hrAttendanceFilterFieldDeco(scheme, isDark);
    final employees = _employees;
    final safeEmployeeId = _safeEmployeeId(
      widget.lookups,
      _employeeId,
      departmentId: _departmentId,
    );

    return Align(
      alignment: Alignment.bottomCenter,
      child: Material(
        color: isDark ? scheme.surface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.filterLogs,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(
                      context,
                      const HrAttendanceFilterResult(reset: true),
                    ),
                    child: Text(l10n.reset),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (widget.lookupsLoading)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: LinearProgressIndicator(minHeight: 2),
                ),
              HrAttendanceFilterDateFields(
                fromDate: _from,
                toDate: _to,
                dateFmt: dateFmt,
                scheme: scheme,
                isDark: isDark,
                l10n: l10n,
                onPickFrom: () => _pickDate(from: true),
                onPickTo: () => _pickDate(from: false),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.department,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              HrAttendanceFilterDropdownField<int>(
                decoration: fieldDeco,
                value: _safeDepartmentId(widget.lookups, _departmentId),
                hint: Text(l10n.allDepartments),
                clearLabel: l10n.allDepartments,
                items: [
                  for (final department in widget.lookups.departments)
                    DropdownMenuItem<int>(
                      value: department.id,
                      child: Text(
                        department.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) {
                  setState(() {
                    _departmentId = value;
                    _employeeId = _safeEmployeeId(
                      widget.lookups,
                      _employeeId,
                      departmentId: value,
                    );
                  });
                },
              ),
              const SizedBox(height: 14),
              Text(
                l10n.employee,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              HrAttendanceFilterDropdownField<String>(
                key: ValueKey('employee-$_departmentId-$safeEmployeeId'),
                decoration: fieldDeco,
                value: safeEmployeeId,
                hint: Text(l10n.selectEmployeeName),
                clearLabel: l10n.selectEmployeeName,
                maxMenuHeight: 200,
                items: [
                  for (final employee in employees)
                    DropdownMenuItem<String>(
                      value: employee.id,
                      child: Text(
                        employee.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _employeeId = value),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => Navigator.pop(
                  context,
                  HrAttendanceFilterResult(
                    departmentId: _departmentId,
                    employeeId: safeEmployeeId,
                    fromDate: _from,
                    toDate: _to,
                  ),
                ),
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: Text(l10n.crmApplyFilters),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              SizedBox(height: MediaQuery.paddingOf(context).bottom + 4),
            ],
            ),
          ),
        ),
      ),
    );
  }
}

int? _safeDepartmentId(AttendanceFilterLookups lookups, int? departmentId) {
  if (departmentId == null) return null;
  for (final department in lookups.departments) {
    if (department.id == departmentId) return departmentId;
  }
  return null;
}

String? _departmentName(AttendanceFilterLookups lookups, int? departmentId) {
  if (departmentId == null) return null;
  for (final department in lookups.departments) {
    if (department.id == departmentId) return department.name;
  }
  return null;
}

String? _safeEmployeeId(
  AttendanceFilterLookups lookups,
  String? employeeId, {
  int? departmentId,
}) {
  if (employeeId == null || employeeId.trim().isEmpty) return null;
  final selectedDepartmentName = _departmentName(lookups, departmentId);
  for (final employee in lookups.employees) {
    if (employee.id != employeeId) continue;
    if (selectedDepartmentName != null &&
        selectedDepartmentName.isNotEmpty &&
        employee.departmentName != selectedDepartmentName) {
      return null;
    }
    return employeeId;
  }
  return null;
}
