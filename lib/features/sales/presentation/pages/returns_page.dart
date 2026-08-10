import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/core/presentation/widgets/entity_list_scaffold.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_return.dart';
import 'package:giroz_erp/features/sales/presentation/cubit/returns_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ReturnsPage extends StatelessWidget {
  const ReturnsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();

    return BlocBuilder<ReturnsCubit, ListViewState<SalesReturn>>(
      builder: (context, state) {
        final cubit = context.read<ReturnsCubit>();
        return EntityListScaffold<SalesReturn>(
          title: l10n.returns,
          showAppBar: false,
          items: state.visibleItems,
          isLoading: state.isLoading,
          query: state.query,
          onSearchChanged: cubit.search,
          statusFilters: ReturnsCubit.statuses,
          selectedStatus: state.statusFilter,
          onStatusFilterChanged: cubit.filterByStatus,
          errorMessage: state.errorMessage,
          onRetry: cubit.load,
          titleBuilder: (item) => item.number,
          subtitleBuilder: (item) =>
              '${item.customerName} • ${item.amount.toStringAsFixed(2)} • ${AppDateFormatter.short(item.returnDate, locale: locale)}',
          statusBuilder: (item) => item.status,
          onAdd: () {
            final id = DateTime.now().millisecondsSinceEpoch.toString();
            cubit.add(
              SalesReturn(
                id: id,
                number: 'RT-$id',
                orderNumber: 'SO-NEW',
                customerName: 'New Customer',
                amount: 300,
                status: 'Pending',
                returnDate: DateTime.now(),
                reason: 'Customer request',
              ),
            );
          },
          onItemTap: (item) {
            final next =
                item.status == 'Pending' ? 'Approved' : item.status;
            cubit.update(item.copyWith(status: next));
          },
        );
      },
    );
  }
}
