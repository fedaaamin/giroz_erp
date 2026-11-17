import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/employee/employee_filter_lookups.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/attendance/hr_attendance_filter_dropdown_field.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_attendance_filter_field_deco.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/employees/hr_employee_filter_result.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrEmployeeFilterForm extends StatelessWidget {
  const HrEmployeeFilterForm({
    super.key,
    required this.lookups,
    required this.queryController,
    required this.departmentId,
    required this.positionId,
    required this.onDepartmentChanged,
    required this.onPositionChanged,
  });

  final EmployeeFilterLookups lookups;
  final TextEditingController queryController;
  final int? departmentId;
  final int? positionId;
  final ValueChanged<int?> onDepartmentChanged;
  final ValueChanged<int?> onPositionChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fieldDeco = hrAttendanceFilterFieldDeco(scheme, isDark);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.search,
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 0.6,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: queryController,
          decoration: fieldDeco.copyWith(
            hintText: l10n.searchEmployeeName,
            prefixIcon: Icon(
              Icons.search_rounded,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.department,
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 0.6,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        HrAttendanceFilterDropdownField<int>(
          decoration: fieldDeco,
          value: departmentId,
          hint: Text(l10n.allDepartments),
          clearLabel: l10n.allDepartments,
          items: [
            for (final department in lookups.departments)
              DropdownMenuItem<int>(
                value: department.id,
                child: Text(
                  department.name,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: onDepartmentChanged,
        ),
        const SizedBox(height: 14),
        Text(
          l10n.position,
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 0.6,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        HrAttendanceFilterDropdownField<int>(
          decoration: fieldDeco,
          value: positionId,
          hint: Text(l10n.choosePosition),
          clearLabel: l10n.choosePosition,
          maxMenuHeight: 200,
          items: [
            for (final position in lookups.positions)
              DropdownMenuItem<int>(
                value: position.id,
                child: Text(
                  position.name,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: onPositionChanged,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(
                  context,
                  const HrEmployeeFilterResult(
                    query: '',
                    reset: true,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(l10n.reset),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => Navigator.pop(
                  context,
                  HrEmployeeFilterResult(
                    query: queryController.text,
                    departmentId: departmentId,
                    positionId: positionId,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(l10n.crmApplyFilters),
              ),
            ),
          ],
        ),
        SizedBox(height: MediaQuery.paddingOf(context).bottom + 4),
      ],
    );
  }
}
