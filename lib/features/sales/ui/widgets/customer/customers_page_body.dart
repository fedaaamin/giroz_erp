import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/logic/cubit/customers_cubit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_load_more_list.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/customer_list_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CustomersPageBody extends StatelessWidget {
  const CustomersPageBody({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<CustomersCubit, ListViewState<QuotationLookupOption>>(
      builder: (context, state) {
        final cubit = context.read<CustomersCubit>();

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
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return CustomerListCard(customer: state.visibleItems[index]);
          },
        );
      },
    );
  }
}
