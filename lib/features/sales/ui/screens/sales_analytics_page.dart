import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/sales_quote_nav_access.dart';
import 'package:giroz_erp/features/dashboard/data/models/module_deep_link.dart';
import 'package:giroz_erp/features/sales/logic/cubit/customers_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/deliveries_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/returns_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/sales_analytics_cubit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/analytics/sales_analytics_view.dart';

class SalesAnalyticsPage extends StatelessWidget {
  const SalesAnalyticsPage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final cubit = sl<SalesAnalyticsCubit>()..load();
            final claims = sl<ClaimsCubit>().state;
            final tab = SalesQuoteNavAccess.resolveTab(
              ModuleDeepLink.consumeSales(),
              claims,
            );
            if (tab != 0) cubit.setBottomNavIndex(tab);
            return cubit;
          },
        ),
        BlocProvider(create: (_) => sl<OrdersCubit>()..load()),
        BlocProvider(create: (_) => sl<DeliveriesCubit>()..load()),
        BlocProvider(create: (_) => sl<QuotationsCubit>()),
        BlocProvider(create: (_) => sl<ReturnsCubit>()..load()),
        BlocProvider(create: (_) => sl<CustomersCubit>()),
      ],
      child: SalesAnalyticsView(onBack: onBack),
    );
  }
}
