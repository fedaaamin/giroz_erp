import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/hr/data/models/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr/logic/cubit/hr_dashboard_filters_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/hr_dashboard_filters_state.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_attendance_filter_fields.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_attendance_filter_result.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_dashboard_sheet_shell.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrAttendanceFilterSheet extends StatefulWidget {
  const HrAttendanceFilterSheet({
    super.key,
    this.initialPayrollId,
    this.initialDepartmentId,
  });

  final int? initialPayrollId;
  final int? initialDepartmentId;

  @override
  State<HrAttendanceFilterSheet> createState() =>
      _HrAttendanceFilterSheetState();
}

class _HrAttendanceFilterSheetState extends State<HrAttendanceFilterSheet> {
  late final HrDashboardFiltersCubit _filtersCubit;
  int? _payrollId;
  int? _departmentId;
  bool _seeded = false;

  @override
  void initState() {
    super.initState();
    _payrollId = widget.initialPayrollId;
    _departmentId = widget.initialDepartmentId;
    _filtersCubit = sl<HrDashboardFiltersCubit>()..load();
  }

  @override
  void dispose() {
    _filtersCubit.close();
    super.dispose();
  }

  void _seedFromLookups(HrDashboardFilterLookups lookups) {
    if (_seeded) return;
    _seeded = true;
    setState(() {
      _payrollId ??=
          lookups.payrolls.isEmpty ? null : lookups.payrolls.first.id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocProvider.value(
      value: _filtersCubit,
      child: HrDashboardSheetShell(
        title: l10n.filterOptions,
        child: BlocConsumer<HrDashboardFiltersCubit, HrDashboardFiltersState>(
          listener: (context, state) {
            if (state.status == HrDashboardFiltersStatus.ready) {
              _seedFromLookups(state.lookups);
            }
          },
          builder: (context, state) {
            if (state.status == HrDashboardFiltersStatus.loading ||
                state.status == HrDashboardFiltersStatus.initial) {
              return const SizedBox(
                height: 180,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (state.status == HrDashboardFiltersStatus.failure) {
              return SizedBox(
                height: 180,
                child: Center(
                  child: Text(
                    state.errorMessage ?? 'Failed to load dashboard filters',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HrAttendanceFilterFields(
                  key: ValueKey('${_payrollId}_$_departmentId'),
                  lookups: state.lookups,
                  payrollId: _payrollId,
                  departmentId: _departmentId,
                  onPayroll: (value) => setState(() => _payrollId = value),
                  onDepartment: (value) =>
                      setState(() => _departmentId = value),
                ),
                const SizedBox(height: 20),
                HrDashboardSheetActions(
                  leftLabel: l10n.reset,
                  rightLabel: l10n.apply,
                  onLeft: () {
                    setState(() {
                      _payrollId = state.lookups.payrolls.isEmpty
                          ? null
                          : state.lookups.payrolls.first.id;
                      _departmentId = null;
                    });
                  },
                  onRight: () => Navigator.pop(
                    context,
                    HrAttendanceFilterResult(
                      payrollId: _payrollId,
                      departmentId: _departmentId,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
