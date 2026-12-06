import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_state.dart';
import 'package:giroz_erp/features/sales/ui/screens/order/orders_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/design/sales_module_app_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SalesOrdersTab extends StatefulWidget {
  const SalesOrdersTab({super.key, this.onHome});

  final VoidCallback? onHome;

  @override
  State<SalesOrdersTab> createState() => _SalesOrdersTabState();
}

class _SalesOrdersTabState extends State<SalesOrdersTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<OrdersCubit>();
      if (cubit.state.status == ListStatus.initial) {
        cubit.load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<OrdersCubit, OrdersListState>(
      builder: (context, ordersState) {
        return Column(
          children: [
            SalesModuleAppBar(
              onHome: widget.onHome,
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
