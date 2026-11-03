import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_state.dart';
import 'package:giroz_erp/features/sales/ui/screens/order/order_details_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_load_more_list.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card/sales_order_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class OrdersPageBody extends StatelessWidget {
  const OrdersPageBody({
    super.key,
    required this.state,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onConfirm,
  });

  final OrdersListState state;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final void Function(SalesOrder order)? onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
              onPressed: () {
                onRefresh();
              },
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }

    if (state.visibleItems.isEmpty) {
      return AppPullRefresh(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.35,
              child: Center(child: Text(l10n.noResults)),
            ),
          ],
        ),
      );
    }

    final cubit = context.read<OrdersCubit>();
    return SalesLoadMoreList(
      onRefresh: onRefresh,
      onNearEnd: onLoadMore,
      itemCount: state.visibleItems.length,
      loadingMore: state.loadingMore,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = state.visibleItems[index];
        return SalesOrderCard(
          order: order,
          onConfirm: order.canConfirm && onConfirm != null
              ? () async => onConfirm!(order)
              : null,
          onTap: () {
            Navigator.of(context).push(
              AppPageRoute<void>(
                builder: (_) => BlocProvider.value(
                  value: cubit,
                  child: OrderDetailsPage(orderId: order.id),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
