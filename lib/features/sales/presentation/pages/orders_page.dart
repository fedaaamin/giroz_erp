import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/core/presentation/widgets/entity_list_scaffold.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/presentation/cubit/orders_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();

    return BlocBuilder<OrdersCubit, ListViewState<SalesOrder>>(
      builder: (context, state) {
        final cubit = context.read<OrdersCubit>();
        return EntityListScaffold<SalesOrder>(
          title: l10n.orders,
          showAppBar: false,
          items: state.visibleItems,
          isLoading: state.isLoading,
          query: state.query,
          onSearchChanged: cubit.search,
          statusFilters: OrdersCubit.statuses,
          selectedStatus: state.statusFilter,
          onStatusFilterChanged: cubit.filterByStatus,
          errorMessage: state.errorMessage,
          onRetry: cubit.load,
          titleBuilder: (item) => item.number,
          subtitleBuilder: (item) =>
              '${item.customerName} • ${item.amount.toStringAsFixed(2)} • ${AppDateFormatter.short(item.orderDate, locale: locale)}',
          statusBuilder: (item) => item.status,
          onAdd: () {
            final id = DateTime.now().millisecondsSinceEpoch.toString();
            cubit.add(
              SalesOrder(
                id: id,
                number: 'SO-$id',
                customerName: 'New Customer',
                amount: 2500,
                status: 'Open',
                orderDate: DateTime.now(),
              ),
            );
          },
          onItemTap: (item) {
            final next = item.status == 'Open' ? 'In Progress' : item.status;
            cubit.update(item.copyWith(status: next));
          },
        );
      },
    );
  }
}
