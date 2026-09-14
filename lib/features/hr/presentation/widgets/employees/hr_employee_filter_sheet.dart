import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/employees_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';


class HrEmployeeFilterResult {
  const HrEmployeeFilterResult({
    required this.query,
    this.department,
    this.position,
    this.contractType,
    required this.showTerminated,
    this.reset = false,
  });

  final String query;
  final String? department;
  final String? position;
  final String? contractType;
  final bool showTerminated;
  final bool reset;
}


class HrEmployeeFilterSheet extends StatefulWidget {
  const HrEmployeeFilterSheet({super.key, 
    required this.initialQuery,
    this.department,
    this.position,
    this.contractType,
    required this.showTerminated,
  });

  final String initialQuery;
  final String? department;
  final String? position;
  final String? contractType;
  final bool showTerminated;

  @override
  State<HrEmployeeFilterSheet> createState() => _HrEmployeeFilterSheetState();
}


class _HrEmployeeFilterSheetState extends State<HrEmployeeFilterSheet> {
  late final TextEditingController _query;
  String? _department;
  String? _position;
  String? _contractType;
  late bool _showTerminated;

  @override
  void initState() {
    super.initState();
    _query = TextEditingController(text: widget.initialQuery);
    _department = widget.department;
    _position = widget.position;
    _contractType = widget.contractType;
    _showTerminated = widget.showTerminated;
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  InputDecoration _deco(ColorScheme scheme, bool isDark, {Widget? prefix}) {
    return InputDecoration(
      filled: true,
      fillColor: isDark
          ? scheme.surfaceContainerHighest.withValues(alpha: 0.45)
          : const Color(0xFFEFF4FF),
      prefixIcon: prefix,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? scheme.surface : Colors.white;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Material(
        color: surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.filters,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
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
                controller: _query,
                decoration: _deco(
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
                          initialValue: _department,
                          decoration: _deco(scheme, isDark),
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
                          onChanged: (v) => setState(() => _department = v),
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
                          initialValue: _position,
                          decoration: _deco(scheme, isDark),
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
                          onChanged: (v) => setState(() => _position = v),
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
                  final selected = _contractType == c;
                  return FilterChip(
                    label: Text(c),
                    selected: selected,
                    onSelected: (_) {
                      setState(() => _contractType = selected ? null : c);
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
                value: _showTerminated,
                onChanged: (v) =>
                    setState(() => _showTerminated = v ?? false),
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
                          query: _query.text,
                          department: _department,
                          position: _position,
                          contractType: _contractType,
                          showTerminated: _showTerminated,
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
          ),
        ),
      ),
    );
  }
}
