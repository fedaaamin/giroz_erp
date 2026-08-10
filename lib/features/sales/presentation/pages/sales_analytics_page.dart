import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/presentation/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/profile/presentation/pages/profile_page.dart';
import 'package:giroz_erp/features/sales/presentation/cubit/deliveries_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/cubit/orders_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/cubit/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/cubit/returns_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/cubit/sales_analytics_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/cubit/sales_analytics_state.dart';
import 'package:giroz_erp/features/sales/presentation/pages/deliveries_page.dart';
import 'package:giroz_erp/features/sales/presentation/pages/orders_page.dart';
import 'package:giroz_erp/features/sales/presentation/pages/quotations_page.dart';
import 'package:giroz_erp/features/sales/presentation/pages/returns_page.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_bottom_nav.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_dashboard_body.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_module_app_bar.dart';
import 'package:giroz_erp/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SalesAnalyticsPage extends StatelessWidget {
  const SalesAnalyticsPage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SalesAnalyticsCubit>()..load(),
      child: _SalesAnalyticsView(onBack: onBack),
    );
  }
}

class _SalesAnalyticsView extends StatelessWidget {
  const _SalesAnalyticsView({this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<SalesAnalyticsCubit, SalesAnalyticsState>(
      builder: (context, state) {
        final index = state.bottomNavIndex.clamp(0, 4);

        return AppScaffoldBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: IndexedStack(
              index: index,
              children: [
                Column(
                  children: [
                    SalesModuleAppBar(
                      onHome: onBack,
                      title: l10n.salesDashboard,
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
                _SalesTabShell(
                  key: const ValueKey('sales-quotes'),
                  onHome: onBack,
                  title: l10n.quotations,
                  child: BlocProvider(
                    create: (_) => sl<QuotationsCubit>()..load(),
                    child: const QuotationsPage(),
                  ),
                ),
                _SalesTabShell(
                  key: const ValueKey('sales-orders'),
                  onHome: onBack,
                  title: l10n.orders,
                  child: BlocProvider(
                    create: (_) => sl<OrdersCubit>()..load(),
                    child: const OrdersPage(),
                  ),
                ),
                _SalesTabShell(
                  key: const ValueKey('sales-logistics'),
                  onHome: onBack,
                  title: l10n.deliveries,
                  child: BlocProvider(
                    create: (_) => sl<DeliveriesCubit>()..load(),
                    child: const DeliveriesPage(),
                  ),
                ),
                _SalesTabShell(
                  key: const ValueKey('sales-returns'),
                  onHome: onBack,
                  title: l10n.returns,
                  child: BlocProvider(
                    create: (_) => sl<ReturnsCubit>()..load(),
                    child: const ReturnsPage(),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: SalesBottomNav(
              index: index,
              onChanged: context.read<SalesAnalyticsCubit>().setBottomNavIndex,
            ),
          ),
        );
      },
    );
  }
}

class _SalesTabShell extends StatelessWidget {
  const _SalesTabShell({
    super.key,
    required this.onHome,
    required this.title,
    required this.child,
  });

  final VoidCallback? onHome;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SalesModuleAppBar(onHome: onHome, title: title),
        Expanded(child: child),
      ],
    );
  }
}
