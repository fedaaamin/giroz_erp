import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/ui/widgets/attendance/hr_attendance_filter_dropdown_field.dart';
import 'package:giroz_erp/features/hr/ui/widgets/attendance/hr_attendance_filter_field_deco.dart';
import 'package:giroz_erp/features/hr_requests/data/models/requests_filter_lookups.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/my_requests_filter_result.dart';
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
        Text(
          l10n.fromDate,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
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
            MyRequestsFilterResult(
              fromDate: fromDate,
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
