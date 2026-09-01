import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/attendance_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/attendance_state.dart';
import 'package:giroz_erp/features/hr/presentation/pages/employee_attendance_month_page.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/attendance_card.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class AttendancePage extends StatelessWidget {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: const ValueKey('hr-attendance-cubit'),
      create: (_) => sl<AttendanceCubit>()..load(),
      child: const _AttendanceView(),
    );
  }
}

/// Hub tab shell: app bar filter + attendance list.
class AttendanceTabView extends StatelessWidget {
  const AttendanceTabView({
    super.key,
    this.onHome,
    this.onAvatar,
  });

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: const ValueKey('hr-attendance-cubit'),
      create: (_) => sl<AttendanceCubit>()..load(),
      child: Column(
        children: [
          BlocBuilder<AttendanceCubit, AttendanceState>(
            buildWhen: (p, n) => p.filtersActive != n.filtersActive,
            builder: (context, state) {
              return HrModuleAppBar(
                onHome: onHome,
                title: AppLocalizations.of(context).attendance,
                searchActive: state.filtersActive,
                onSearch: () => _AttendanceView.openFilters(context),
                onAvatar: onAvatar,
              );
            },
          ),
          const Expanded(child: _AttendanceView(showAppBar: false)),
        ],
      ),
    );
  }
}

class _AttendanceView extends StatelessWidget {
  const _AttendanceView({this.showAppBar = true});

  final bool showAppBar;

  static Future<void> openFilters(BuildContext context) async {
    final cubit = context.read<AttendanceCubit>();
    final state = cubit.state;
    final result = await showModalBottomSheet<_AttendanceFilterResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => _AttendanceFilterSheet(
        employeeQuery: state.employeeQuery,
        department: state.department,
        fromDate: state.fromDate,
        toDate: state.toDate,
      ),
    );
    if (result == null || !context.mounted) return;
    if (result.reset) {
      cubit.resetFilters();
      return;
    }
    cubit.applyFilters(
      employeeQuery: result.employeeQuery,
      department: result.department,
      fromDate: result.fromDate,
      toDate: result.toDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<AttendanceCubit, AttendanceState>(
      builder: (context, state) {
        final cubit = context.read<AttendanceCubit>();

        if (state.isLoading && state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.hasError && state.items.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.errorMessage ?? l10n.errorGeneric),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: cubit.load,
                  child: Text(l10n.retry),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: cubit.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              if (showAppBar) ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    tooltip: l10n.filterOptions,
                    onPressed: () => openFilters(context),
                    icon: Icon(Icons.tune_rounded, color: AppColors.secondary),
                  ),
                ),
              ],
              if (state.visibleItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: Center(
                    child: Text(
                      l10n.noResults,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                )
              else
                ...cubit.employeeCards(state.visibleItems).map(
                  (record) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: AttendanceCard(
                      record: record,
                      onTap: () {
                        final month = DateTime(
                          record.date.year,
                          record.date.month,
                        );
                        final history = cubit.monthHistoryFor(
                          record.employeeName,
                          month,
                        );
                        Navigator.of(context).push(
                          AppPageRoute<void>(
                            builder: (_) => EmployeeAttendanceMonthPage(
                              employeeName: record.employeeName,
                              department: record.department,
                              month: month,
                              records: history,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _AttendanceFilterResult {
  const _AttendanceFilterResult({
    required this.employeeQuery,
    this.department,
    this.fromDate,
    this.toDate,
    this.reset = false,
  });

  final String employeeQuery;
  final String? department;
  final DateTime? fromDate;
  final DateTime? toDate;
  final bool reset;
}

class _AttendanceFilterSheet extends StatefulWidget {
  const _AttendanceFilterSheet({
    required this.employeeQuery,
    this.department,
    this.fromDate,
    this.toDate,
  });

  final String employeeQuery;
  final String? department;
  final DateTime? fromDate;
  final DateTime? toDate;

  @override
  State<_AttendanceFilterSheet> createState() => _AttendanceFilterSheetState();
}

class _AttendanceFilterSheetState extends State<_AttendanceFilterSheet> {
  late final TextEditingController _employee;
  String? _department;
  DateTime? _from;
  DateTime? _to;

  @override
  void initState() {
    super.initState();
    _employee = TextEditingController(text: widget.employeeQuery);
    _department = widget.department;
    _from = widget.fromDate;
    _to = widget.toDate;
  }

  @override
  void dispose() {
    _employee.dispose();
    super.dispose();
  }

  InputDecoration _deco(ColorScheme scheme, bool isDark) {
    return InputDecoration(
      filled: true,
      fillColor: isDark
          ? scheme.surfaceContainerHighest.withValues(alpha: 0.45)
          : const Color(0xFFE7EEFF),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }

  Future<void> _pickDate({required bool from}) async {
    final initial = from ? _from : _to ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked == null) return;
    setState(() {
      if (from) {
        _from = picked;
      } else {
        _to = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFmt = DateFormat('yyyy-MM-dd');

    return Align(
      alignment: Alignment.bottomCenter,
      child: Material(
        color: isDark ? scheme.surface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.filterLogs,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(
                      context,
                      const _AttendanceFilterResult(
                        employeeQuery: '',
                        reset: true,
                      ),
                    ),
                    child: Text(l10n.reset),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                        InkWell(
                          onTap: () => _pickDate(from: true),
                          borderRadius: BorderRadius.circular(12),
                          child: InputDecorator(
                            decoration: _deco(scheme, isDark),
                            child: Text(
                              _from == null ? l10n.selectDate : dateFmt.format(_from!),
                            ),
                          ),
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
                          l10n.toDate,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: () => _pickDate(from: false),
                          borderRadius: BorderRadius.circular(12),
                          child: InputDecorator(
                            decoration: _deco(scheme, isDark),
                            child: Text(
                              _to == null ? l10n.selectDate : dateFmt.format(_to!),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                l10n.employee,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _employee,
                decoration: _deco(scheme, isDark).copyWith(
                  hintText: l10n.searchEmployeeName,
                  prefixIcon: Icon(
                    Icons.person_search_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.department,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _department,
                decoration: _deco(scheme, isDark),
                hint: Text(l10n.allDepartments),
                items: [
                  DropdownMenuItem<String>(
                    value: null,
                    child: Text(l10n.allDepartments),
                  ),
                  for (final d in AttendanceCubit.departments)
                    DropdownMenuItem(value: d, child: Text(d)),
                ],
                onChanged: (v) => setState(() => _department = v),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => Navigator.pop(
                  context,
                  _AttendanceFilterResult(
                    employeeQuery: _employee.text,
                    department: _department,
                    fromDate: _from,
                    toDate: _to,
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
          ),
        ),
      ),
    );
  }
}
