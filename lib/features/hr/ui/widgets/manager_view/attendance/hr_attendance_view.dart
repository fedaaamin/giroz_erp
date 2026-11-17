import 'package:flutter/material.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance.dart';
import 'package:giroz_erp/features/hr/logic/cubit/attendance/attendance_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/attendance/attendance_state.dart';
import 'package:giroz_erp/features/hr/ui/screens/manager_view/employee_attendance_month_page.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/attendance/hr_attendance_filter_result.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/attendance/hr_attendance_filter_sheet.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/attendance/hr_my_check_in_card.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/attendance_card.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_filter_sheet_shell.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrAttendanceView extends StatefulWidget {
  const  HrAttendanceView({
    super.key,
    this.showAppBar = true,
    this.showMyCheckIn = true,
  });

  final bool showAppBar;
  final bool showMyCheckIn;

  static Future<void> openFilters(BuildContext context) async {
    final cubit = context.read<AttendanceCubit>();
    await cubit.loadFilterLookups();
    if (!context.mounted) return;
    final state = cubit.state;
    final result = await showHrFilterSheet<HrAttendanceFilterResult>(
      context: context,
      builder: (_) => HrAttendanceFilterSheet(
        lookups: state.lookups,
        lookupsLoading: state.lookupsLoading,
        departmentId: state.departmentId,
        employeeId: state.employeeId,
        fromDate: state.fromDate,
        toDate: state.toDate,
      ),
    );
    if (result == null || !context.mounted) return;
    if (result.reset) {
      await cubit.resetFilters();
      return;
    }
    await cubit.applyFilters(
      departmentId: result.departmentId,
      employeeId: result.employeeId,
      fromDate: result.fromDate,
      toDate: result.toDate,
    );
  }

  @override
  State<HrAttendanceView> createState() => _HrAttendanceViewState();
}

class _HrAttendanceViewState extends State<HrAttendanceView> {
  bool _loadMoreQueued = false;
  bool _openingEmployee = false;

  Future<void> _refresh() => context.read<AttendanceCubit>().load();

  void _queueLoadMore(ScrollMetrics metrics) {
    if (_loadMoreQueued) return;
    if (!metrics.hasContentDimensions) return;
    final cubit = context.read<AttendanceCubit>();
    final state = cubit.state;
    if (state.isLoading || state.loadingMore || !state.hasNextPage) return;

    final nearEnd = metrics.maxScrollExtent > 0 && metrics.extentAfter <= 280;
    final shortList = metrics.maxScrollExtent <= 0;
    if (!nearEnd && !shortList) return;

    _loadMoreQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMoreQueued = false;
      if (!mounted) return;
      context.read<AttendanceCubit>().loadMore();
    });
  }

  bool _onScroll(ScrollNotification notification) {
    _queueLoadMore(notification.metrics);
    return false;
  }

  Future<void> _openEmployeeHistory(Attendance record) async {
    if (_openingEmployee) return;
    final l10n = AppLocalizations.of(context);
    final employeeId = (record.employeeId ?? '').trim();
    if (employeeId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric)),
      );
      return;
    }

    final month = DateTime(record.date.year, record.date.month);
    final cubit = context.read<AttendanceCubit>();

    _openingEmployee = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final records = await cubit.fetchEmployeeMonthHistory(
        employeeId: employeeId,
        month: month,
      );
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();

      await Navigator.of(context).push(
        AppPageRoute<void>(
          builder: (_) => EmployeeAttendanceMonthPage(
            employeeName: record.employeeName,
            department: record.department,
            month: month,
            records: records,
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric)),
      );
    } finally {
      _openingEmployee = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<AttendanceCubit, AttendanceState>(
      builder: (context, state) {
        final cubit = context.read<AttendanceCubit>();
        final cards = state.visibleItems;
        final loadingMore = state.loadingMore;

        if (!widget.showMyCheckIn && state.isLoading && state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!widget.showMyCheckIn && state.hasError && state.items.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.errorMessage ?? l10n.errorGeneric),
                const SizedBox(height: 12),
                FilledButton(onPressed: cubit.load, child: Text(l10n.retry)),
              ],
            ),
          );
        }

        return NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: AppPullRefresh(
            onRefresh: _refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.showAppBar)
                          Align(
                            alignment: Alignment.centerRight,
                            child: IconButton(
                              tooltip: l10n.filterOptions,
                              onPressed: () =>
                                  HrAttendanceView.openFilters(context),
                              icon: const Icon(
                                Icons.tune_rounded,
                                color: AppColors.secondary,
                              ),
                            ),
                          ),
                        if (widget.showMyCheckIn) ...[
                          const HrMyCheckInCard(),
                          const SizedBox(height: 16),
                          Text(
                            l10n.employees,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  ),
                ),
                if (state.isLoading && state.items.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  )
                else if (state.hasError && state.items.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Column(
                        children: [
                          Text(state.errorMessage ?? l10n.errorGeneric),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: cubit.load,
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (cards.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 32),
                      child: Center(
                        child: Text(
                          l10n.noResults,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ),
                    ),
                  )
                else ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                    sliver: SliverList.separated(
                      itemCount: cards.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final record = cards[index];
                        return AttendanceCard(
                          record: record,
                          onTap: () => _openEmployeeHistory(record),
                        );
                      },
                    ),
                  ),
                  if (loadingMore)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
