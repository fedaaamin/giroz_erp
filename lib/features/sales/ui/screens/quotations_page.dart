import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/claims/crm_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/sales/data/models/quotation.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/ui/screens/order_details_page.dart';
import 'package:giroz_erp/features/sales/ui/screens/quotation_details_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_load_more_list.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation_sheet.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_card.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotations_search_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationsPage extends StatelessWidget {
  const QuotationsPage({super.key});

  static Future<void> _confirmQuotation(
    BuildContext context,
    QuotationsCubit cubit,
    Quotation item,
    AppLocalizations l10n,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await cubit.confirm(item.id);
      if (!context.mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.quotationConfirmed)));
    } catch (error) {
      if (!context.mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${l10n.errorGeneric}: $error')),
        );
    }
  }

  static Future<void> _convertQuotation(
    BuildContext context,
    QuotationsCubit cubit,
    Quotation item,
    AppLocalizations l10n,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final result = await cubit.convertToOrder(item);
      if (!context.mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.quotationConvertedToOrder)),
        );
      final ordersCubit = context.read<OrdersCubit>();
      await Navigator.of(context).push(
        AppPageRoute<void>(
          builder: (_) => BlocProvider.value(
            value: ordersCubit,
            child: OrderDetailsPage(orderId: result.salesOrderId),
          ),
        ),
      );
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
    final cubit = context.read<QuotationsCubit>();
    final state = cubit.state;
    final result = await showQuotationsSearchSheet(
      context: context,
      initial: QuotationsSearchFilters(
        associatedBy: cubit.associatedByFilter,
        status: state.statusFilter,
        query: state.query,
      ),
    );
    if (result == null || !context.mounted) return;
    if (result.query.isEmpty &&
        result.status == null &&
        result.associatedBy == null) {
      cubit.resetFilters();
    } else {
      cubit.applyFilters(
        query: result.query,
        status: result.status,
        associatedBy: result.associatedBy,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<ClaimsCubit, ClaimsState>(
      buildWhen: (prev, next) =>
          prev.claimCodes != next.claimCodes || prev.status != next.status,
      builder: (context, claims) {
        final canCreate = CrmClaimAccess.canCreateQuotation(claims);

        return BlocBuilder<QuotationsCubit, ListViewState<Quotation>>(
          builder: (context, state) {
            final cubit = context.read<QuotationsCubit>();

            return Scaffold(
              backgroundColor: Colors.transparent,
              floatingActionButton: canCreate
                  ? FloatingActionButton(
                      heroTag: null,
                      onPressed: () async {
                        final quotation = await showAddQuotationSheet(context);
                        if (quotation == null || !context.mounted) return;
                        await cubit.add(quotation);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(content: Text(l10n.quotationCreated)),
                          );
                      },
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.add, size: 28),
                    )
                  : null,
              body: _buildBody(context, state, cubit, l10n),
            );
          },
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    ListViewState<Quotation> state,
    QuotationsCubit cubit,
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
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final item = state.visibleItems[index];
        return QuotationCard(
          quotation: item,
          onTap: () {
            Navigator.of(context).push(
              AppPageRoute<void>(
                builder: (_) => BlocProvider.value(
                  value: cubit,
                  child: QuotationDetailsPage(quotationId: item.id),
                ),
              ),
            );
          },
          onConfirm: item.canConfirm
              ? () => _confirmQuotation(context, cubit, item, l10n)
              : null,
          onConvertToOrder: item.canConvertToOrder
              ? () => _convertQuotation(context, cubit, item, l10n)
              : null,
        );
      },
    );
  }
}
