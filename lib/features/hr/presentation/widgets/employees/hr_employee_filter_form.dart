import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/employees_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/employees/hr_employee_filter_field_deco.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/employees/hr_employee_filter_result.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrEmployeeFilterForm extends StatelessWidget {
  const HrEmployeeFilterForm({
    super.key,
    required this.queryController,
    required this.department,
    required this.position,
    required this.contractType,
    required this.showTerminated,
    required this.onDepartmentChanged,
    required this.onPositionChanged,
    required this.onContractTypeChanged,
    required this.onShowTerminatedChanged,
  });

  final TextEditingController queryController;
  final String? department;
  final String? position;
  final String? contractType;
  final bool showTerminated;
  final ValueChanged<String?> onDepartmentChanged;
  final ValueChanged<String?> onPositionChanged;
  final ValueChanged<String?> onContractTypeChanged;
  final ValueChanged<bool> onShowTerminatedChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
          decoration: hrEmployeeFilterFieldDeco(
            scheme,
            isDark,
            prefix: Icon(
              Icons.search_rounded,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
            ),
          ).copyWith(hintText: l10n.searchEmployeeName),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: department,
                    decoration: hrEmployeeFilterFieldDeco(scheme, isDark),
                    hint: Text(
                      l10n.chooseDepartment,
                      overflow: TextOverflow.ellipsis,
                    ),
                    items: [
                      for (final d in EmployeesCubit.departments)
                        DropdownMenuItem(
                          value: d,
                          child: Text(
                            d,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: onDepartmentChanged,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: position,
                    decoration: hrEmployeeFilterFieldDeco(scheme, isDark),
                    hint: Text(
                      l10n.choosePosition,
                      overflow: TextOverflow.ellipsis,
                    ),
                    items: [
                      for (final p in EmployeesCubit.positions)
                        DropdownMenuItem(
                          value: p,
                          child: Text(
                            p,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: onPositionChanged,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          l10n.contractType,
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 0.6,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: EmployeesCubit.contractTypes.map((c) {
            final selected = contractType == c;
            return FilterChip(
              label: Text(c),
              selected: selected,
              onSelected: (_) {
                onContractTypeChanged(selected ? null : c);
              },
              selectedColor: AppColors.secondary.withValues(alpha: 0.14),
              checkmarkColor: AppColors.secondary,
              side: BorderSide(
                color: selected
                    ? AppColors.secondary
                    : scheme.outlineVariant.withValues(alpha: 0.3),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: showTerminated,
          onChanged: (v) => onShowTerminatedChanged(v ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(
            l10n.showTerminatedEmployees,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? scheme.onSurface : AppColors.onSurface,
            ),
          ),
          activeColor: AppColors.secondary,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(
                  context,
                  const HrEmployeeFilterResult(
                    query: '',
                    showTerminated: false,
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
                    department: department,
                    position: position,
                    contractType: contractType,
                    showTerminated: showTerminated,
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
