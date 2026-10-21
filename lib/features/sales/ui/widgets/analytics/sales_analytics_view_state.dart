import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/routing/app_tab_switcher.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/claims/sales_quote_nav_access.dart';
import 'package:giroz_erp/features/dashboard/data/models/module_deep_link.dart';
import 'package:giroz_erp/features/profile/ui/screens/profile_page.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/sales_analytics_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/sales_analytics_state.dart';
import 'package:giroz_erp/features/sales/ui/widgets/analytics/sales_analytics_view.dart';
import 'package:giroz_erp/features/sales/ui/widgets/analytics/sales_deliveries_tab.dart';
import 'package:giroz_erp/features/sales/ui/widgets/analytics/sales_orders_tab.dart';
import 'package:giroz_erp/features/sales/ui/widgets/analytics/sales_quotations_tab.dart';
import 'package:giroz_erp/features/sales/ui/widgets/analytics/sales_returns_tab.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/sales_bottom_nav.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/sales_dashboard_body.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/sales_filter_dialog.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/sales_module_app_bar.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/add_sales_order_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SalesAnalyticsViewState extends State<SalesAnalyticsView> {
  @override
  void initState() {
    super.initState();
    if (ModuleDeepLink.consumeSalesOrderCreate()) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openCreateOrder());
    }
  }

  Future<void> _openCreateOrder() async {
    if (!mounted) return;
    final order = await showAddSalesOrderSheet(context);
    if (order == null || !mounted) return;
    await context.read<OrdersCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocListener<ClaimsCubit, ClaimsState>(
      listenWhen: (prev, next) =>
          prev.claimCodes != next.claimCodes || prev.status != next.status,
      listener: (context, claims) {
        final sales = context.read<SalesAnalyticsCubit>();
        final resolved = SalesQuoteNavAccess.resolveTab(
          claims,
          sales.state.bottomNavIndex,
        );
        if (resolved != sales.state.bottomNavIndex) {
          sales.setBottomNavIndex(resolved);
        }
      },
      child: BlocBuilder<ClaimsCubit, ClaimsState>(
        buildWhen: (prev, next) =>
            prev.claimCodes != next.claimCodes || prev.status != next.status,
        builder: (context, claims) {
          final visibleTabs = SalesQuoteNavAccess.visibleTabs(claims);

          return BlocBuilder<SalesAnalyticsCubit, SalesAnalyticsState>(
            builder: (context, state) {
              final index = SalesQuoteNavAccess.resolveTab(
                claims,
                state.bottomNavIndex.clamp(0, 4),
              );

              return AppScaffoldBackground(
                child: Scaffold(
                  backgroundColor: Colors.transparent,
                  body: AppTabSwitcher(
                    child: KeyedSubtree(
                      key: ValueKey<int>(index),
                      child: switch (index) {
                        1 => SalesQuotationsTab(onHome: widget.onBack),
                        2 => SalesOrdersTab(onHome: widget.onBack),
                        3 => SalesDeliveriesTab(onHome: widget.onBack),
                        4 => SalesReturnsTab(onHome: widget.onBack),
                        _ => Column(
                          children: [
                            SalesModuleAppBar(
                              onHome: widget.onBack,
                              title: l10n.salesDashboard,
                              searchActive: state.filters.isActive,
                              onSearch: () async {
                                final result = await showSalesFilterDialog(
                                  context: context,
                                  initial: state.filters,
                                );
                                if (result == null || !context.mounted) {
                                  return;
                                }
                                context
                                    .read<SalesAnalyticsCubit>()
                                    .applyFilters(result);
                              },
                              onAvatar: () {
                                Navigator.of(context).push(
                                  AppPageRoute<void>(
                                    builder: (_) => const ProfilePage(),
                                  ),
                                );
                              },
                            ),
                            Expanded(child: SalesDashboardBody(state: state)),
                          ],
                        ),
                      },
                    ),
                  ),
                  bottomNavigationBar: SalesBottomNav(
                    index: index,
                    visibleTabs: visibleTabs,
                    onChanged: context
                        .read<SalesAnalyticsCubit>()
                        .setBottomNavIndex,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
