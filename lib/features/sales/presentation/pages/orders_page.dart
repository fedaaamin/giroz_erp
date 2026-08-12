import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/delivery.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/presentation/cubit/deliveries_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/cubit/orders_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/cubit/orders_state.dart';
import 'package:giroz_erp/features/sales/presentation/dashboard/cubit/sales_analytics_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/pages/order_details_page.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/add_sales_order_sheet.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/sales_order/sales_order_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

import '../widgets/sales_order/orders_advanced_search_sheet.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  static const _deliveriesTabIndex = 3;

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

  Future<void> _sendToDelivery(
    BuildContext context,
    SalesOrder order,
  ) async {
    final l10n = AppLocalizations.of(context);
    final deliveriesCubit = context.read<DeliveriesCubit>();
    final already = deliveriesCubit.state.items.any(
      (d) =>
          d.orderNumber == order.number ||
          d.orderNumber == '#${order.number}' ||
          d.orderNumber.replaceFirst('#', '') ==
              order.number.replaceFirst('#', ''),
    );
    if (already) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.orderAlreadyInDelivery)));
      context.read<SalesAnalyticsCubit>().setBottomNavIndex(_deliveriesTabIndex);
      return;
    }

    final id = DateTime.now().millisecondsSinceEpoch.toString();
    await deliveriesCubit.add(
      Delivery(
        id: 'dl_$id',
        number: 'DL-$id',
        orderNumber: order.number.replaceFirst('#', ''),
        customerName: order.customerName,
        status: 'Pending',
        deliveryDate: order.expectedDelivery ??
            DateTime.now().add(const Duration(days: 2)),
        createdAt: DateTime.now(),
        phone: order.primaryContact,
        shippingAddress: order.shippingAddress ?? order.billingAddress,
        packagesCount: order.lineItems.isEmpty ? 1 : order.lineItems.length,
        notes: order.notes,
        lineItems: order.lineItems
            .map(
              (e) => DeliveryLineItem(
                name: e.name,
                quantity: e.quantity,
                sku: e.sku,
                unit: e.unit,
              ),
            )
            .toList(growable: false),
      ),
    );

    if (!context.mounted) return;
    await context.read<OrdersCubit>().update(
          order.copyWith(status: 'Processing'),
        );
    if (!context.mounted) return;

    context.read<SalesAnalyticsCubit>().setBottomNavIndex(_deliveriesTabIndex);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.orderMovedToDelivery)));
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
              await cubit.add(order);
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
      return RefreshIndicator(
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

    return RefreshIndicator(
      onRefresh: cubit.load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        itemCount: state.visibleItems.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final order = state.visibleItems[index];
          return SalesOrderCard(
            order: order,
            onDeliver: () => _sendToDelivery(context, order),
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
      ),
    );
  }
}
