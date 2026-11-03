import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/order_advanced_filters.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_state.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/add_sales_order_sheet.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/orders_page_body.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

import '../../widgets/sales_order/orders_advanced_search_sheet.dart';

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

    return BlocBuilder<ClaimsCubit, ClaimsState>(
      builder: (context, claims) {
        return BlocBuilder<OrdersCubit, OrdersListState>(
          builder: (context, state) {
            final cubit = context.read<OrdersCubit>();
            final canCreate = SalesClaimAccess.canOpenOrderForm(claims);
            final canConfirm = SalesClaimAccess.canConfirmOrder(claims);

            return Scaffold(
              backgroundColor: Colors.transparent,
              floatingActionButton: canCreate
                  ? FloatingActionButton(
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
                    )
                  : null,
              body: OrdersPageBody(
                state: state,
                onRefresh: cubit.load,
                onLoadMore: cubit.loadMore,
                onConfirm: canConfirm
                    ? (order) => _confirmOrder(context, cubit, order, l10n)
                    : null,
              ),
            );
          },
        );
      },
    );
  }
}
