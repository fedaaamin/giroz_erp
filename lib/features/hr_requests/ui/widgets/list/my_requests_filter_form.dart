import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_attendance_filter_field_deco.dart';
import 'package:giroz_erp/features/hr_requests/data/models/requests_filter_lookups.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/shared/requests_filter_field_label.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/shared/requests_filter_status_field.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/shared/requests_filter_type_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class MyRequestsFilterForm extends StatelessWidget {
  const MyRequestsFilterForm({
    super.key,
    required this.lookups,
    required this.fromDate,
    required this.requestTypeId,
    required this.statusId,
    required this.onPickFromDate,
    required this.onRequestTypeChanged,
    required this.onStatusChanged,
  });

  final RequestsFilterLookups lookups;
  final DateTime? fromDate;
  final int? requestTypeId;
  final int? statusId;
  final VoidCallback onPickFromDate;
  final ValueChanged<int?> onRequestTypeChanged;
  final ValueChanged<int?> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fieldDeco = hrAttendanceFilterFieldDeco(scheme, isDark);
    final dateFmt = DateFormat('yyyy-MM-dd');

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RequestsFilterFieldLabel(text: l10n.fromDate),
        const SizedBox(height: 6),
        SizedBox(
          height: 48,
          child: InkWell(
            onTap: onPickFromDate,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: fieldDeco,
              child: Text(
                fromDate == null ? l10n.selectDate : dateFmt.format(fromDate!),
                style: TextStyle(fontSize: 14, color: scheme.onSurface),
              ),
            ),
          ),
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
