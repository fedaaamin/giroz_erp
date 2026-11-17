import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/attendance/hr_attendance_filter_dropdown_field.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_attendance_filter_field_deco.dart';
import 'package:giroz_erp/features/hr_requests/data/models/requests_filter_lookups.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/shared/requests_filter_field_label.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/shared/requests_filter_status_field.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/shared/requests_filter_type_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TeamRequestsFilterForm extends StatelessWidget {
  const TeamRequestsFilterForm({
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
        RequestsFilterFieldLabel(text: l10n.employee),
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
        RequestsFilterTypeField(
          requestTypes: lookups.requestTypes,
          value: requestTypeId,
          onChanged: onRequestTypeChanged,
        ),
        const SizedBox(height: 14),
        RequestsFilterStatusField(
          statuses: lookups.statuses,
          value: statusId,
          onChanged: onStatusChanged,
        ),
      ],
    );
  }
}
