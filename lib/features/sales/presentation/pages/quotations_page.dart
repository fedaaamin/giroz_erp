import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/core/presentation/widgets/entity_list_scaffold.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/sales/domain/entities/quotation.dart';
import 'package:giroz_erp/features/sales/presentation/cubit/quotations_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationsPage extends StatelessWidget {
  const QuotationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();

    return BlocBuilder<QuotationsCubit, ListViewState<Quotation>>(
      builder: (context, state) {
        final cubit = context.read<QuotationsCubit>();
        return EntityListScaffold<Quotation>(
          title: l10n.quotations,
          showAppBar: false,
          items: state.visibleItems,
          isLoading: state.isLoading,
          query: state.query,
          onSearchChanged: cubit.search,
          statusFilters: QuotationsCubit.statuses,
          selectedStatus: state.statusFilter,
          onStatusFilterChanged: cubit.filterByStatus,
          errorMessage: state.errorMessage,
          onRetry: cubit.load,
          titleBuilder: (item) => item.number,
          subtitleBuilder: (item) =>
              '${item.customerName} • ${item.amount.toStringAsFixed(2)} • ${AppDateFormatter.short(item.createdAt, locale: locale)}',
          statusBuilder: (item) => item.status,
          onAdd: () {
            final id = DateTime.now().millisecondsSinceEpoch.toString();
            cubit.add(
              Quotation(
                id: id,
                number: 'QT-$id',
                customerName: 'New Customer',
                amount: 1000,
                status: 'Draft',
                createdAt: DateTime.now(),
              ),
            );
          },
          onItemTap: (item) {
            final nextStatus = item.status == 'Draft' ? 'Pending' : item.status;
            cubit.update(item.copyWith(status: nextStatus));
          },
        );
      },
    );
  }
}
