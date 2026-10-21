import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_state.dart';
import 'package:giroz_erp/features/sales/ui/screens/order_details_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_load_more_list.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/add_sales_order_sheet.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

import '../widgets/sales_order/orders_advanced_search_sheet.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  static Future<void> _confirmOrder(
    BuildContext context,
    OrdersCubit cubit,
    SalesOrder order,
    AppLocalizations l10n,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await cubit.confirm(order.id);
      if (!context.mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.orderApproved)));
    } catch (error) {
      if (!context.mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${l10n.errorGeneric}: $error')),
        );
    }
  }

  static Future<void> openSearch(BuildContext context) async {
    final cubit = context.read<OrdersCubit>();
    final state = cubit.state;
    final result = await showOrdersAdvancedSearchSheet(
      context: context,
      initial: OrdersAdvancedFilters(
        salesRep: state.salesRepFilter,
        status: state.statusFilter,
        query: state.query,
      ),
    );
    if (result == null || !context.mounted) return;
    if (result.query.isEmpty &&
        result.status == null &&
        result.salesRep == null) {
      cubit.resetFilters();
    } else {
      cubit.applyFilters(
        query: result.query,
        status: result.status,
        salesRep: result.salesRep,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<OrdersCubit, OrdersListState>(
      builder: (context, state) {
        final cubit = context.read<OrdersCubit>();

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton(
            heroTag: null,
            onPressed: () async {
              final order = await showAddSalesOrderSheet(context);
              if (order == null || !context.mounted) return;
              await cubit.load();
            },
            backgroundColor: AppColors.secondary,
            foregroundColor: Colors.white,
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.add, size: 28),
          ),
          body: _buildBody(context, state, cubit, l10n),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    OrdersListState state,
    OrdersCubit cubit,
    AppLocalizations l10n,
  ) {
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
              onPressed: cubit.load,
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }

    if (state.visibleItems.isEmpty) {
      return AppPullRefresh(
        onRefresh: cubit.load,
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

    return SalesLoadMoreList(
      onRefresh: cubit.load,
      onNearEnd: cubit.loadMore,
      itemCount: state.visibleItems.length,
      loadingMore: state.loadingMore,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = state.visibleItems[index];
        return SalesOrderCard(
          order: order,
          onConfirm: order.canConfirm
              ? () => _confirmOrder(context, cubit, order, l10n)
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
