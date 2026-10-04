import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/delivery.dart';
import 'package:giroz_erp/features/sales/logic/cubit/deliveries_cubit.dart';
import 'package:giroz_erp/features/sales/ui/screens/delivery_details_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/add_delivery_sheet.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/deliveries_search_sheet.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/delivery_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class DeliveriesPage extends StatelessWidget {
  const DeliveriesPage({super.key});

  static Future<void> openSearch(BuildContext context) async {
    final cubit = context.read<DeliveriesCubit>();
    final state = cubit.state;
    final result = await showDeliveriesSearchSheet(
      context: context,
      customers: cubit.customerOptions,
      initial: DeliveriesSearchFilters(
        customer: cubit.customerFilter,
        status: state.statusFilter,
        query: state.query,
      ),
    );
    if (result == null || !context.mounted) return;
    if (result.query.isEmpty &&
        result.status == null &&
        result.customer == null) {
      cubit.resetFilters();
    } else {
      cubit.applyFilters(
        query: result.query,
        status: result.status,
        customer: result.customer,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<DeliveriesCubit, ListViewState<Delivery>>(
      builder: (context, state) {
        final cubit = context.read<DeliveriesCubit>();

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton(
            heroTag: null,
            onPressed: () async {
              final delivery = await showAddDeliverySheet(context);
              if (delivery == null || !context.mounted) return;
              await cubit.add(delivery);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(content: Text(l10n.deliveryCreated)),
                );
            },
            backgroundColor: AppColors.secondary,
            foregroundColor: Colors.white,
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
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
    ListViewState<Delivery> state,
    DeliveriesCubit cubit,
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
            FilledButton(onPressed: cubit.load, child: Text(l10n.retry)),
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

    return AppPullRefresh(
      onRefresh: cubit.load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
        itemCount: state.visibleItems.length,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final item = state.visibleItems[index];
          return DeliveryCard(
            delivery: item,
            onTap: () {
              Navigator.of(context).push(
                AppPageRoute<void>(
                  builder: (_) => BlocProvider.value(
                    value: cubit,
                    child: DeliveryDetailsPage(deliveryId: item.id),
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
