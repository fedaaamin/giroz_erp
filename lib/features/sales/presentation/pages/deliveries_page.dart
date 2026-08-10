import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/core/presentation/widgets/entity_list_scaffold.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/sales/domain/entities/delivery.dart';
import 'package:giroz_erp/features/sales/presentation/cubit/deliveries_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class DeliveriesPage extends StatelessWidget {
  const DeliveriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();

    return BlocBuilder<DeliveriesCubit, ListViewState<Delivery>>(
      builder: (context, state) {
        final cubit = context.read<DeliveriesCubit>();
        return EntityListScaffold<Delivery>(
          title: l10n.deliveries,
          showAppBar: false,
          items: state.visibleItems,
          isLoading: state.isLoading,
          query: state.query,
          onSearchChanged: cubit.search,
          statusFilters: DeliveriesCubit.statuses,
          selectedStatus: state.statusFilter,
          onStatusFilterChanged: cubit.filterByStatus,
          errorMessage: state.errorMessage,
          onRetry: cubit.load,
          titleBuilder: (item) => item.number,
          subtitleBuilder: (item) =>
              '${item.customerName} • ${item.orderNumber} • ${AppDateFormatter.short(item.deliveryDate, locale: locale)}',
          statusBuilder: (item) => item.status,
          onAdd: () {
            final id = DateTime.now().millisecondsSinceEpoch.toString();
            cubit.add(
              Delivery(
                id: id,
                number: 'DL-$id',
                orderNumber: 'SO-NEW',
                customerName: 'New Customer',
                status: 'Pending',
                deliveryDate: DateTime.now().add(const Duration(days: 2)),
              ),
            );
          },
          onItemTap: (item) {
            final next =
                item.status == 'Pending' ? 'In Progress' : item.status;
            cubit.update(item.copyWith(status: next));
          },
        );
      },
    );
  }
}
