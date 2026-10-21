import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/routing/app_tab_switcher.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/claims/sales_quote_nav_access.dart';
import 'package:giroz_erp/features/profile/ui/screens/profile_page.dart';
import 'package:giroz_erp/features/sales/data/models/delivery.dart';
import 'package:giroz_erp/features/sales/data/models/quotation.dart';
import 'package:giroz_erp/features/sales/data/models/sales_return.dart';
import 'package:giroz_erp/features/sales/logic/cubit/deliveries_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_state.dart';
import 'package:giroz_erp/features/sales/logic/cubit/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/returns_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/sales_analytics_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/sales_analytics_state.dart';
import 'package:giroz_erp/features/sales/ui/screens/deliveries_page.dart';
import 'package:giroz_erp/features/sales/ui/screens/orders_page.dart';
import 'package:giroz_erp/features/sales/ui/screens/quotations_page.dart';
import 'package:giroz_erp/features/sales/ui/screens/returns_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/add_sales_order_sheet.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/sales_bottom_nav.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/sales_dashboard_body.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/sales_filter_dialog.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/sales_module_app_bar.dart';
import 'package:giroz_erp/features/dashboard/data/models/module_deep_link.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SalesAnalyticsPage extends StatelessWidget {
  const SalesAnalyticsPage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            final cubit = sl<SalesAnalyticsCubit>()..load();
            final claims = context.read<ClaimsCubit>().state;
            final tab = SalesQuoteNavAccess.resolveTab(
              claims,
              ModuleDeepLink.consumeSales(),
            );
            if (tab != 0) cubit.setBottomNavIndex(tab);
            return cubit;
          },
        ),
        BlocProvider(create: (_) => sl<OrdersCubit>()..load()),
        BlocProvider(create: (_) => sl<DeliveriesCubit>()..load()),
        BlocProvider(create: (_) => sl<QuotationsCubit>()),
        BlocProvider(create: (_) => sl<ReturnsCubit>()..load()),
      ],
      child: _SalesAnalyticsView(onBack: onBack),
    );
  }
}

class _SalesAnalyticsView extends StatefulWidget {
  const _SalesAnalyticsView({this.onBack});

  final VoidCallback? onBack;

  @override
  State<_SalesAnalyticsView> createState() => _SalesAnalyticsViewState();
}

class _SalesAnalyticsViewState extends State<_SalesAnalyticsView> {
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
                        1 => _QuotationsTab(onHome: widget.onBack),
                        2 => _OrdersTab(onHome: widget.onBack),
                        3 => _DeliveriesTab(onHome: widget.onBack),
                        4 => _ReturnsTab(onHome: widget.onBack),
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

class _QuotationsTab extends StatefulWidget {
  const _QuotationsTab({this.onHome});

  final VoidCallback? onHome;

  @override
  State<_QuotationsTab> createState() => _QuotationsTabState();
}

class _QuotationsTabState extends State<_QuotationsTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<QuotationsCubit>();
      if (cubit.state.status == ListStatus.initial) {
        cubit.load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<QuotationsCubit, ListViewState<Quotation>>(
      builder: (context, quotesState) {
        final cubit = context.read<QuotationsCubit>();
        return Column(
          children: [
            SalesModuleAppBar(
              onHome: widget.onHome,
              title: l10n.quotations,
              searchActive: cubit.filtersActive,
              onSearch: () => QuotationsPage.openSearch(context),
              onAvatar: () {
                Navigator.of(
                  context,
                ).push(AppPageRoute<void>(builder: (_) => const ProfilePage()));
              },
            ),
            const Expanded(child: QuotationsPage()),
          ],
        );
      },
    );
  }
}

class _OrdersTab extends StatelessWidget {
  const _OrdersTab({this.onHome});

  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<OrdersCubit, OrdersListState>(
      builder: (context, ordersState) {
        return Column(
          children: [
            SalesModuleAppBar(
              onHome: onHome,
              title: l10n.salesOrdersTitle,
              searchActive: ordersState.filtersActive,
              onSearch: () => OrdersPage.openSearch(context),
            ),
            const Expanded(child: OrdersPage()),
          ],
        );
      },
    );
  }
}

class _DeliveriesTab extends StatelessWidget {
  const _DeliveriesTab({this.onHome});

  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<DeliveriesCubit, ListViewState<Delivery>>(
      builder: (context, _) {
        final cubit = context.read<DeliveriesCubit>();
        return Column(
          children: [
            SalesModuleAppBar(
              onHome: onHome,
              title: l10n.deliveries,
              searchActive: cubit.filtersActive,
              onSearch: () => DeliveriesPage.openSearch(context),
              onAvatar: () {
                Navigator.of(
                  context,
                ).push(AppPageRoute<void>(builder: (_) => const ProfilePage()));
              },
            ),
            const Expanded(child: DeliveriesPage()),
          ],
        );
      },
    );
  }
}

class _ReturnsTab extends StatelessWidget {
  const _ReturnsTab({this.onHome});

  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<ReturnsCubit, ListViewState<SalesReturn>>(
      builder: (context, _) {
        final cubit = context.read<ReturnsCubit>();
        return Column(
          children: [
            SalesModuleAppBar(
              onHome: onHome,
              title: l10n.returns,
              searchActive: cubit.filtersActive,
              onSearch: () => ReturnsPage.openSearch(context),
              onAvatar: () {
                Navigator.of(
                  context,
                ).push(AppPageRoute<void>(builder: (_) => const ProfilePage()));
              },
            ),
            const Expanded(child: ReturnsPage()),
          ],
        );
      },
    );
  }
}
