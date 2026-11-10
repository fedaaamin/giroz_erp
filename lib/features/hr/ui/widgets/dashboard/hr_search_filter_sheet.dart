import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/hr/data/models/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr/logic/cubit/hr_dashboard_filters_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/hr_dashboard_filters_state.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_dashboard_sheet_shell.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_search_filter_fields.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_search_filter_result.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrSearchFilterSheet extends StatefulWidget {
  const HrSearchFilterSheet({super.key});

  @override
  State<HrSearchFilterSheet> createState() => _HrSearchFilterSheetState();
}

class _HrSearchFilterSheetState extends State<HrSearchFilterSheet> {
  late final HrDashboardFiltersCubit _filtersCubit;
  int? _payrollId;
  int? _departmentId;
  String? _employeeId;
  bool _seeded = false;

  @override
  void initState() {
    super.initState();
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
      _payrollId = lookups.payrolls.isEmpty ? null : lookups.payrolls.first.id;
    });
  }

  HrSearchFilterResult _buildResult(HrDashboardFilterLookups lookups) {
    HrDashboardPayrollLookup? payroll;
    for (final item in lookups.payrolls) {
      if (item.id == _payrollId) {
        payroll = item;
        break;
      }
    }

    String? departmentName;
    for (final item in lookups.departments) {
      if (item.id == _departmentId) {
        departmentName = item.name;
        break;
      }
    }

    String? employeeName;
    for (final item in lookups.employees) {
      if (item.id == _employeeId) {
        employeeName = item.name;
        break;
      }
    }

    return HrSearchFilterResult(
      payrollId: _payrollId,
      payrollName: payroll?.name,
      departmentId: _departmentId,
      departmentName: departmentName,
      employeeId: _employeeId,
      employeeName: employeeName,
      month: payroll?.startDate?.month,
      year: payroll?.startDate?.year,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocProvider.value(
      value: _filtersCubit,
      child: HrDashboardSheetShell(
        title: l10n.advancedSearch,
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
                HrSearchFilterFields(
                  key: ValueKey(
                    '${_payrollId}_${_departmentId}_$_employeeId',
                  ),
                  lookups: state.lookups,
                  payrollId: _payrollId,
                  departmentId: _departmentId,
                  employeeId: _employeeId,
                  onPayroll: (value) => setState(() => _payrollId = value),
                  onDepartment: (value) => setState(() {
                    _departmentId = value;
                    _employeeId = null;
                  }),
                  onEmployee: (value) => setState(() => _employeeId = value),
                ),
                const SizedBox(height: 20),
                HrDashboardSheetActions(
                  leftLabel: l10n.cancel,
                  rightLabel: l10n.search,
                  onLeft: () => Navigator.pop(context),
                  onRight: () => Navigator.pop(
                    context,
                    _buildResult(state.lookups),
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
