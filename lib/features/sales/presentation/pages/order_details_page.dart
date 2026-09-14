import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/orders_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/orders_state.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/order_details/order_details_view.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class OrderDetailsPage extends StatelessWidget {
  const OrderDetailsPage({
    super.key,
    required this.orderId,
    this.onHome,
  });

  final String orderId;
  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<OrdersCubit, OrdersListState>(
      builder: (context, state) {
        final matches = state.items.where((e) => e.id == orderId);
        final order = matches.isEmpty ? null : matches.first;
        if (order == null) {
          return AppScaffoldBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                title: Text(l10n.orderDetails),
                backgroundColor: Colors.transparent,
              ),
              body: Center(child: Text(l10n.noResults)),
            ),
          );
        }

        return OrderDetailsView(
          order: order,
          onHome: onHome,
        );
      },
    );
  }
}
