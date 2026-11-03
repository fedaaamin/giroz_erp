import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/delivery.dart';
import 'package:giroz_erp/features/sales/logic/cubit/deliveries_cubit.dart';
import 'package:giroz_erp/features/sales/ui/screens/delivery/created_delivery_details_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/deliveries_page_body.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/delivery_search/deliveries_search_filters.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/delivery_search/deliveries_search_sheet.dart';

class DeliveriesPage extends StatelessWidget {
  const DeliveriesPage({super.key});

  Future<void> _openDelivery(BuildContext context, String id) async {
    final cubit = context.read<DeliveriesCubit>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final delivery = await cubit.fetchDetail(id);
      if (!context.mounted) return;
      navigator.pop();
      navigator.push(
        AppPageRoute<void>(
          builder: (_) => CreatedDeliveryDetailsPage(
            delivery: delivery,
            cubit: cubit,
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  static Future<void> openSearch(BuildContext context) async {
    final cubit = context.read<DeliveriesCubit>();
    final state = cubit.state;
    final result = await showDeliveriesSearchSheet(
      context: context,
      initial: DeliveriesSearchFilters(
        status: state.statusFilter,
        query: state.query,
      ),
    );
    if (result == null || !context.mounted) return;
    if (result.query.isEmpty && result.status == null) {
      cubit.resetFilters();
    } else {
      cubit.applyFilters(
        query: result.query,
        status: result.status,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeliveriesCubit, ListViewState<Delivery>>(
      builder: (context, state) {
        final cubit = context.read<DeliveriesCubit>();

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: DeliveriesPageBody(
            state: state,
            onRefresh: cubit.load,
            onLoadMore: cubit.loadMore,
            onOpen: (id) => _openDelivery(context, id),
          ),
        );
      },
    );
  }
}
