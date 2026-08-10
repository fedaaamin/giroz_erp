import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/list_view_state.dart';
import 'package:giroz_erp/core/presentation/widgets/entity_list_scaffold.dart';
import 'package:giroz_erp/features/crm/domain/entities/customer.dart';
import 'package:giroz_erp/features/crm/presentation/cubit/customers_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CustomersPage extends StatelessWidget {
  const CustomersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<CustomersCubit, ListViewState<Customer>>(
      builder: (context, state) {
        final cubit = context.read<CustomersCubit>();
        return EntityListScaffold<Customer>(
          title: l10n.customers,
          showAppBar: false,
          items: state.visibleItems,
          isLoading: state.isLoading,
          query: state.query,
          onSearchChanged: cubit.search,
          statusFilters: CustomersCubit.statuses,
          selectedStatus: state.statusFilter,
          onStatusFilterChanged: cubit.filterByStatus,
          errorMessage: state.errorMessage,
          onRetry: cubit.load,
          titleBuilder: (item) => item.name,
          subtitleBuilder: (item) =>
              '${item.industry} • LTV ${item.lifetimeValue.toStringAsFixed(0)} • ${item.phone}',
          statusBuilder: (item) => item.status,
          onAdd: () {
            final id = DateTime.now().millisecondsSinceEpoch.toString();
            cubit.add(
              Customer(
                id: id,
                name: 'New Customer',
                industry: 'General',
                email: 'customer_$id@example.com',
                phone: '+971500000000',
                status: 'Active',
                lifetimeValue: 0,
              ),
            );
          },
          onItemTap: (item) {
            final next = item.status == 'Active' ? 'Inactive' : 'Active';
            cubit.update(item.copyWith(status: next));
          },
        );
      },
    );
  }
}
