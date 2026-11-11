import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/hr/logic/cubit/payroll_periods_cubit.dart';
import 'package:giroz_erp/features/hr/ui/screens/payroll_period_details_page.dart';
import 'package:giroz_erp/features/hr/ui/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/hr/ui/widgets/payroll/hr_payroll_app_bar_search_field.dart';
import 'package:giroz_erp/features/hr/ui/widgets/payroll/hr_payroll_soft_tones.dart';
import 'package:giroz_erp/features/hr/ui/widgets/payroll/hr_payroll_widgets.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrPayrollListView extends StatefulWidget {
  const HrPayrollListView({super.key, this.onHome, this.onAvatar});

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  @override
  State<HrPayrollListView> createState() => _HrPayrollListViewState();
}

class _HrPayrollListViewState extends State<HrPayrollListView> {
  static final _money = NumberFormat('#,##0.###');
  static final _date = DateFormat('M/d/yyyy');

  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  bool _searchOpen = false;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _toggleSearch(PayrollPeriodsCubit cubit) {
    setState(() {
      _searchOpen = !_searchOpen;
      if (_searchOpen) {
        _searchFocusNode.requestFocus();
        return;
      }
      _searchController.clear();
      cubit.setQuery('');
      _searchFocusNode.unfocus();
    });
  }

  void _clearSearch(PayrollPeriodsCubit cubit) {
    _searchController.clear();
    cubit.setQuery('');
    setState(() {});
    _searchFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cubit = context.read<PayrollPeriodsCubit>();

    return ColoredBox(
      color: isDark ? scheme.surface : HrPayrollSoftTones.canvas,
      child: Column(
        children: [
          BlocBuilder<PayrollPeriodsCubit, PayrollPeriodsState>(
            buildWhen: (previous, next) => previous.query != next.query,
            builder: (context, state) {
              final searchActive =
                  _searchOpen || state.query.trim().isNotEmpty;
              return HrModuleAppBar(
                onHome: widget.onHome,
                title: l10n.payroll,
                onAvatar: widget.onAvatar,
                searchActive: searchActive,
                onSearch: () => _toggleSearch(cubit),
                center: _searchOpen
                    ? HrPayrollAppBarSearchField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        hintText: l10n.searchPayroll,
                        isDark: isDark,
                        scheme: scheme,
                        onChanged: cubit.setQuery,
                        onClear: () => _clearSearch(cubit),
                      )
                    : null,
              );
            },
          ),
          Expanded(
            child: BlocBuilder<PayrollPeriodsCubit, PayrollPeriodsState>(
              builder: (context, state) {
                if (state.isLoading && state.periods.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == PayrollPeriodsStatus.failure &&
                    state.periods.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(state.errorMessage ?? l10n.errorGeneric),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => cubit.load(),
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  );
                }

                final latestId = state.latestPeriodId;
                final visible = state.visible;
                return AppPullRefresh(
                  onRefresh: () => cubit.load(),
                  child: visible.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: MediaQuery.sizeOf(context).height * 0.25,
                            ),
                            Center(
                              child: Text(
                                state.query.trim().isEmpty
                                    ? l10n.noPayrollFound
                                    : l10n.noSearchResults,
                                style: TextStyle(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                          itemCount: visible.length,
                          separatorBuilder: (_, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final period = visible[index];
                            return HrPayrollPeriodCard(
                              period: period,
                              isLatest: period.id == latestId,
                              money: _money,
                              dateFmt: _date,
                              isDark: isDark,
                              scheme: scheme,
                              onTap: () async {
                                await Navigator.of(context).push(
                                  AppPageRoute<void>(
                                    builder: (_) => PayrollPeriodDetailsPage(
                                      periodId: period.id,
                                    ),
                                  ),
                                );
                                if (context.mounted) {
                                  cubit.load();
                                }
                              },
                            );
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
