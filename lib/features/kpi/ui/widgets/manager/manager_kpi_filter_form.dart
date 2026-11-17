import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/attendance/hr_attendance_filter_dropdown_field.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_attendance_filter_field_deco.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_filter_lookups.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_filter_result.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ManagerKpiFilterForm extends StatelessWidget {
  const ManagerKpiFilterForm({
    super.key,
    required this.lookups,
    required this.queryController,
    required this.employeeId,
    required this.statusId,
    required this.cycleId,
    required this.onEmployeeChanged,
    required this.onStatusChanged,
    required this.onCycleChanged,
  });

  final KpiFilterLookups lookups;
  final TextEditingController queryController;
  final String? employeeId;
  final int? statusId;
  final String? cycleId;
  final ValueChanged<String?> onEmployeeChanged;
  final ValueChanged<int?> onStatusChanged;
  final ValueChanged<String?> onCycleChanged;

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
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: queryController,
          textInputAction: TextInputAction.search,
          decoration: fieldDeco.copyWith(
            hintText: l10n.search,
            prefixIcon: Icon(
              Icons.search_rounded,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
            ),
          ),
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
          decoration: fieldDeco,
          value: employeeId,
          hint: Text(l10n.selectEmployeeName),
          clearLabel: l10n.selectEmployeeName,
          maxMenuHeight: 200,
          items: [
            for (final employee in lookups.employees)
              DropdownMenuItem<String>(
                value: employee.id,
                child: Text(employee.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onEmployeeChanged,
        ),
        const SizedBox(height: 14),
        Text(
          l10n.status,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        HrAttendanceFilterDropdownField<int>(
          decoration: fieldDeco,
          value: statusId,
          hint: Text(l10n.status),
          clearLabel: l10n.status,
          maxMenuHeight: 200,
          items: [
            for (final status in lookups.statuses)
              DropdownMenuItem<int>(
                value: status.id,
                child: Text(status.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onStatusChanged,
        ),
        const SizedBox(height: 14),
        Text(
          l10n.cycles,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        HrAttendanceFilterDropdownField<String>(
          decoration: fieldDeco,
          value: cycleId,
          hint: Text(l10n.cycles),
          clearLabel: l10n.cycles,
          maxMenuHeight: 200,
          items: [
            for (final cycle in lookups.cycles)
              DropdownMenuItem<String>(
                value: cycle.id,
                child: Text(cycle.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onCycleChanged,
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => Navigator.pop(
            context,
            ManagerKpiFilterResult(
              query: queryController.text,
              employeeId: employeeId,
              statusId: statusId,
              cycleId: cycleId,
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
    );
  }
}
