import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/attendance/hr_attendance_filter_dropdown_field.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_attendance_filter_field_deco.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/shared/requests_filter_field_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class RequestsFilterTypeField extends StatelessWidget {
  const RequestsFilterTypeField({
    super.key,
    required this.requestTypes,
    required this.value,
    required this.onChanged,
  });

  final List<HrDashboardIdName> requestTypes;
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
        RequestsFilterFieldLabel(text: l10n.requestType),
        const SizedBox(height: 6),
        HrAttendanceFilterDropdownField<int>(
          decoration: fieldDeco,
          value: value,
          hint: Text(l10n.requestType),
          clearLabel: l10n.requestType,
          maxMenuHeight: 200,
          items: [
            for (final type in requestTypes)
              DropdownMenuItem<int>(
                value: type.id,
                child: Text(type.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
}
