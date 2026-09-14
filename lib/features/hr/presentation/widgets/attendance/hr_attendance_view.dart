import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/attendance_cubit.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/attendance_state.dart';
import 'package:giroz_erp/features/hr/presentation/pages/employee_attendance_month_page.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/attendance_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/attendance/hr_attendance_filter_sheet.dart';


class HrAttendanceView extends StatelessWidget {
  const HrAttendanceView({super.key, this.showAppBar = true});

  final bool showAppBar;

  static Future<void> openFilters(BuildContext context) async {
    final cubit = context.read<AttendanceCubit>();
    final state = cubit.state;
    final result = await showModalBottomSheet<HrAttendanceFilterResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => HrAttendanceFilterSheet(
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
