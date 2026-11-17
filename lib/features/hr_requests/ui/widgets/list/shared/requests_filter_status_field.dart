import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/attendance/hr_attendance_filter_dropdown_field.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_attendance_filter_field_deco.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/shared/requests_filter_field_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class RequestsFilterStatusField extends StatelessWidget {
  const RequestsFilterStatusField({
    super.key,
    required this.statuses,
    required this.value,
    required this.onChanged,
  });

  final List<HrDashboardIdName> statuses;
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fieldDeco = hrAttendanceFilterFieldDeco(scheme, isDark);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RequestsFilterFieldLabel(text: l10n.status),
        const SizedBox(height: 6),
        HrAttendanceFilterDropdownField<int>(
          decoration: fieldDeco,
          value: value,
          hint: Text(l10n.status),
          clearLabel: l10n.status,
          maxMenuHeight: 200,
          items: [
            for (final status in statuses)
              DropdownMenuItem<int>(
                value: status.id,
                child: Text(status.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
}
