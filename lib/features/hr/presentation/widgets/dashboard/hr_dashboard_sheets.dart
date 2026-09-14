import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_text.dart';


// ─── Sheets ─────────────────────────────────────────────────────────────────

Future<bool> showHrSearchFilterModal(BuildContext context) async {
  final result = await showModalBottomSheet<HrPayslipFilterResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (ctx) => const HrSearchFilterSheet(),
  );
  return result != null;
}


class HrFilterSheet extends StatefulWidget {
  const HrFilterSheet({super.key, 
    required this.title,
    required this.label,
    required this.value,
    required this.options,
    required this.applyLabel,
    required this.cancelLabel,
  });

  final String title;
  final String label;
  final String value;
  final List<String> options;
  final String applyLabel;
  final String cancelLabel;

  @override
  State<HrFilterSheet> createState() => _HrFilterSheetState();
}


class _HrFilterSheetState extends State<HrFilterSheet> {
  late String _value;

  @override
  void initState() {
    super.initState();
    _value = widget.value;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? scheme.surface : Colors.white;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Material(
        color: surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            10,
            20,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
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
                widget.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _value,
                decoration: hrDashboardFieldDeco(scheme, isDark),
                items: widget.options
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _value = v);
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: isDark
                              ? scheme.surfaceContainerHigh
                              : const Color(0xFFF4F6F9),
                          foregroundColor: scheme.onSurface,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(widget.cancelLabel),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context, _value),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(widget.applyLabel),
                      ),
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


class HrPayslipFilterResult {
  const HrPayslipFilterResult({this.payroll, this.department, this.employee});
  final String? payroll;
  final String? department;
  final String? employee;
}


class HrPayslipFilterSheet extends StatefulWidget {
  const HrPayslipFilterSheet({super.key});

  @override
  State<HrPayslipFilterSheet> createState() => _HrPayslipFilterSheetState();
}


class _HrPayslipFilterSheetState extends State<HrPayslipFilterSheet> {
  String? _payroll = '08-July_14-July_2026';
  String? _department = 'finance department';
  String? _employee;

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
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            10,
            20,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.filterOptions,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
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
              _label(context, hrDashboardText(context, 'Select PayRoll')),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _payroll,
                decoration: hrDashboardFieldDeco(scheme, isDark),
                items: [
                  DropdownMenuItem(
                    value: '08-July_14-July_2026',
                    child: Text(
                      '08-July_14-July_2026',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: '01-July_07-July_2026',
                    child: Text(
                      '01-July_07-July_2026',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _payroll = v),
              ),
              const SizedBox(height: 12),
              _label(context, hrDashboardText(context, 'Select Department')),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _department,
                decoration: hrDashboardFieldDeco(scheme, isDark),
                items: [
                  DropdownMenuItem(
                    value: 'finance department',
                    child: Text(hrDashboardText(context, 'finance department')),
                  ),
                  DropdownMenuItem(
                    value: 'engineering',
                    child: Text(hrDashboardText(context, 'engineering')),
                  ),
                  DropdownMenuItem(
                    value: 'human resources',
                    child: Text(hrDashboardText(context, 'human resources')),
                  ),
                ],
                onChanged: (v) => setState(() => _department = v),
              ),
              const SizedBox(height: 12),
              _label(context, hrDashboardText(context, 'Select Employees')),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _employee,
                decoration: hrDashboardFieldDeco(scheme, isDark),
                hint: Text(l10n.pleaseSelect),
                items: [
                  DropdownMenuItem(
                    value: 'Elena Rodriguez',
                    child: Text('Elena Rodriguez'),
                  ),
                  DropdownMenuItem(value: 'John Doe', child: Text('John Doe')),
                  DropdownMenuItem(
                    value: 'Jane Smith',
                    child: Text('Jane Smith'),
                  ),
                ],
                onChanged: (v) => setState(() => _employee = v),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: () {
                          setState(() {
                            _payroll = '08-July_14-July_2026';
                            _department = 'finance department';
                            _employee = null;
                          });
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: isDark
                              ? scheme.surfaceContainerHigh
                              : const Color(0xFFF4F6F9),
                          foregroundColor: scheme.onSurface,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(l10n.reset),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(
                          context,
                          HrPayslipFilterResult(
                            payroll: _payroll,
                            department: _department,
                            employee: _employee,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(l10n.apply),
                      ),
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

  Widget _label(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      );
}


class HrSearchFilterSheet extends StatefulWidget {
  const HrSearchFilterSheet({super.key});

  @override
  State<HrSearchFilterSheet> createState() => _HrSearchFilterSheetState();
}


class _HrSearchFilterSheetState extends State<HrSearchFilterSheet> {
  String? _payroll = '08-July_14-July_2026';
  String? _department = 'finance department';
  String? _employee;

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
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            10,
            20,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.advancedSearch,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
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
                hrDashboardText(context, 'Select PayRoll'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _payroll,
                decoration: hrDashboardFieldDeco(scheme, isDark),
                items: [
                  DropdownMenuItem(
                    value: '08-July_14-July_2026',
                    child: Text(
                      '08-July_14-July_2026',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: '01-July_07-July_2026',
                    child: Text(
                      '01-July_07-July_2026',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _payroll = v),
              ),
              const SizedBox(height: 12),
              Text(
                hrDashboardText(context, 'Select Department'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _department,
                decoration: hrDashboardFieldDeco(scheme, isDark),
                items: [
                  DropdownMenuItem(
                    value: 'finance department',
                    child: Text(hrDashboardText(context, 'finance department')),
                  ),
                  DropdownMenuItem(
                    value: 'engineering',
                    child: Text(hrDashboardText(context, 'engineering')),
                  ),
                  DropdownMenuItem(
                    value: 'human resources',
                    child: Text(hrDashboardText(context, 'human resources')),
                  ),
                ],
                onChanged: (v) => setState(() => _department = v),
              ),
              const SizedBox(height: 12),
              Text(
                hrDashboardText(context, 'Select Employees'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _employee,
                decoration: hrDashboardFieldDeco(scheme, isDark),
                hint: Text(l10n.pleaseSelect),
                items: [
                  DropdownMenuItem(value: 'John Doe', child: Text('John Doe')),
                  DropdownMenuItem(
                    value: 'Jane Smith',
                    child: Text('Jane Smith'),
                  ),
                  DropdownMenuItem(
                    value: 'Elena Rodriguez',
                    child: Text('Elena Rodriguez'),
                  ),
                ],
                onChanged: (v) => setState(() => _employee = v),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: isDark
                              ? scheme.surfaceContainerHigh
                              : const Color(0xFFF4F6F9),
                          foregroundColor: scheme.onSurface,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(l10n.cancel),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(
                          context,
                          HrPayslipFilterResult(
                            payroll: _payroll,
                            department: _department,
                            employee: _employee,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(l10n.search),
                      ),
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


InputDecoration hrDashboardFieldDeco(ColorScheme scheme, bool isDark) => InputDecoration(
      filled: true,
      fillColor: isDark ? scheme.surfaceContainerLowest : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );

// ─── Cards / charts ─────────────────────────────────────────────────────────
