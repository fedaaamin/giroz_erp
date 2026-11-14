import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/ui/widgets/attendance/hr_attendance_filter_dropdown_field.dart';
import 'package:giroz_erp/features/hr/ui/widgets/attendance/hr_attendance_filter_field_deco.dart';
import 'package:giroz_erp/features/hr_requests/data/models/requests_filter_lookups.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_requests_filter_result.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrRequestsFilterForm extends StatelessWidget {
  const HrRequestsFilterForm({
    super.key,
    required this.lookups,
    required this.employeeId,
    required this.requestTypeId,
    required this.statusId,
    required this.onEmployeeChanged,
    required this.onRequestTypeChanged,
    required this.onStatusChanged,
  });

  final RequestsFilterLookups lookups;
  final String? employeeId;
  final int? requestTypeId;
  final int? statusId;
  final ValueChanged<String?> onEmployeeChanged;
  final ValueChanged<int?> onRequestTypeChanged;
  final ValueChanged<int?> onStatusChanged;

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
          l10n.requestType,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        HrAttendanceFilterDropdownField<int>(
          decoration: fieldDeco,
          value: requestTypeId,
          hint: Text(l10n.requestType),
          clearLabel: l10n.requestType,
          maxMenuHeight: 200,
          items: [
            for (final type in lookups.requestTypes)
              DropdownMenuItem<int>(
                value: type.id,
                child: Text(type.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onRequestTypeChanged,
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
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => Navigator.pop(
            context,
            HrRequestsFilterResult(
              employeeId: employeeId,
              requestTypeId: requestTypeId,
              statusId: statusId,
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
