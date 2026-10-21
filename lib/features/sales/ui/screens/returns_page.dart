import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/sales_return.dart';
import 'package:giroz_erp/features/sales/logic/cubit/returns_cubit.dart';
import 'package:giroz_erp/features/sales/ui/screens/return_details_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_load_more_list.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/add_return_sheet.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_card.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/returns_search_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ReturnsPage extends StatelessWidget {
  const ReturnsPage({super.key});

  static Future<void> openSearch(BuildContext context) async {
    final cubit = context.read<ReturnsCubit>();
    final state = cubit.state;
    final result = await showReturnsSearchSheet(
      context: context,
      customers: cubit.customerOptions,
      statuses: cubit.statusOptions,
      initial: ReturnsSearchFilters(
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

    return BlocBuilder<ReturnsCubit, ListViewState<SalesReturn>>(
      builder: (context, state) {
        final cubit = context.read<ReturnsCubit>();

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton(
            heroTag: null,
            onPressed: () async {
              final request = await showAddReturnSheet(context);
              if (request == null || !context.mounted) return;
              try {
                await cubit.add(request);
              } catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text('$error')));
                return;
              }
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(content: Text(l10n.returnCreated)),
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
    ListViewState<SalesReturn> state,
    ReturnsCubit cubit,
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

    return SalesLoadMoreList(
      onRefresh: cubit.load,
      onNearEnd: cubit.loadMore,
      itemCount: state.visibleItems.length,
      loadingMore: state.loadingMore,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = state.visibleItems[index];
        return ReturnCard(
          salesReturn: item,
          onTap: () {
            Navigator.of(context).push(
              AppPageRoute<void>(
                builder: (_) => BlocProvider.value(
                  value: cubit,
                  child: ReturnDetailsPage(returnId: item.id),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
