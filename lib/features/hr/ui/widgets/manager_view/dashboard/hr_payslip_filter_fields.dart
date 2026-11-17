import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_date_range_type.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_filter_sheet_shell.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_from_to_date_fields.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_safe_selected_id.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrPayslipFilterFields extends StatelessWidget {
  const HrPayslipFilterFields({
    super.key,
    required this.lookups,
    required this.dateRangeTypeId,
    required this.employeeId,
    required this.fromDate,
    required this.toDate,
    required this.onDateRangeType,
    required this.onEmployee,
    required this.onPickFrom,
    required this.onPickTo,
  });

  final HrDashboardFilterLookups lookups;
  final String? dateRangeTypeId;
  final String? employeeId;
  final DateTime? fromDate;
  final DateTime? toDate;
  final ValueChanged<String?> onDateRangeType;
  final ValueChanged<String?> onEmployee;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedName = _nameFor(lookups, dateRangeTypeId);
    final showCustom = isCustomDateRangeType(
      id: dateRangeTypeId,
      name: selectedName,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HrFilterFieldLabel(l10n.dateRangeType),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: safeSelectedId(
            existingIds: lookups.dateRangeTypes.map((item) => item.id),
            id: dateRangeTypeId,
          ),
          decoration: hrFilterFieldDeco(scheme, isDark),
          hint: Text(l10n.pleaseSelect),
          items: [
            for (final item in lookups.dateRangeTypes)
              DropdownMenuItem(
                value: item.id,
                child: Text(item.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onDateRangeType,
        ),
        if (showCustom) ...[
          const SizedBox(height: 12),
          HrFromToDateFields(
            fromLabel: l10n.fromDate,
            toLabel: l10n.toDate,
            fromDate: fromDate,
            toDate: toDate,
            onPickFrom: onPickFrom,
            onPickTo: onPickTo,
            decoration: hrFilterFieldDeco(scheme, isDark).copyWith(
              suffixIcon: Icon(
                Icons.calendar_today_rounded,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
            ),
            labelStyle: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
        ],
        const SizedBox(height: 12),
        HrFilterFieldLabel(l10n.employee),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: safeSelectedId(
            existingIds: lookups.employees.map((employee) => employee.id),
            id: employeeId,
          ),
          decoration: hrFilterFieldDeco(scheme, isDark),
          hint: Text(l10n.pleaseSelect),
          items: [
            for (final employee in lookups.employees)
              DropdownMenuItem(
                value: employee.id,
                child: Text(employee.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onEmployee,
        ),
      ],
    );
  }
}

String? _nameFor(HrDashboardFilterLookups lookups, String? id) {
  if (id == null) return null;
  for (final item in lookups.dateRangeTypes) {
    if (item.id == id) return item.name;
  }
  return null;
}

