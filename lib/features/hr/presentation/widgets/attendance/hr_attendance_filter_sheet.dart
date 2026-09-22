import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/attendance_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/attendance/hr_attendance_filter_date_fields.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/attendance/hr_attendance_filter_field_deco.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/attendance/hr_attendance_filter_result.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

export 'package:giroz_erp/features/hr/presentation/widgets/attendance/hr_attendance_filter_result.dart';

class HrAttendanceFilterSheet extends StatefulWidget {
  const HrAttendanceFilterSheet({
    super.key,
    required this.employeeQuery,
    this.department,
    this.fromDate,
    this.toDate,
  });

  final String employeeQuery;
  final String? department;
  final DateTime? fromDate;
  final DateTime? toDate;

  @override
  State<HrAttendanceFilterSheet> createState() =>
      _HrAttendanceFilterSheetState();
}

class _HrAttendanceFilterSheetState extends State<HrAttendanceFilterSheet> {
  late final TextEditingController _employee;
  String? _department;
  DateTime? _from;
  DateTime? _to;

  @override
  void initState() {
    super.initState();
    _employee = TextEditingController(text: widget.employeeQuery);
    _department = widget.department;
    _from = widget.fromDate;
    _to = widget.toDate;
  }

  @override
  void dispose() {
    _employee.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFmt = DateFormat('yyyy-MM-dd');
    final fieldDeco = hrAttendanceFilterFieldDeco(scheme, isDark);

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
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(
                      context,
                      const HrAttendanceFilterResult(
                        employeeQuery: '',
                        reset: true,
                      ),
                    ),
                    child: Text(l10n.reset),
                  ),
                ],
              ),
              const SizedBox(height: 12),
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
                l10n.employee,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _employee,
                decoration: fieldDeco.copyWith(
                  hintText: l10n.searchEmployeeName,
                  prefixIcon: Icon(
                    Icons.person_search_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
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
              DropdownButtonFormField<String>(
                initialValue: _department,
                decoration: fieldDeco,
                hint: Text(l10n.allDepartments),
                items: [
                  DropdownMenuItem<String>(
                    value: null,
                    child: Text(l10n.allDepartments),
                  ),
                  for (final d in AttendanceCubit.departments)
                    DropdownMenuItem(value: d, child: Text(d)),
                ],
                onChanged: (v) => setState(() => _department = v),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => Navigator.pop(
                  context,
                  HrAttendanceFilterResult(
                    employeeQuery: _employee.text,
                    department: _department,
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
    );
  }
}
