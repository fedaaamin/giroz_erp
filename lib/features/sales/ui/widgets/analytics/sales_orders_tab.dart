import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_state.dart';
import 'package:giroz_erp/features/sales/ui/screens/order/orders_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/design/sales_module_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SalesOrdersTab extends StatelessWidget {
  const SalesOrdersTab({super.key, this.onHome});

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
