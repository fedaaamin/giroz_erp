import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';
import 'package:giroz_erp/features/sales/logic/cubit/orders_cubit.dart';
import 'package:giroz_erp/features/sales/logic/cubit/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/ui/screens/order/order_details_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/sheet/add_quotation_sheet.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotations_page_body.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotations_search_filters.dart';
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
        ..showSnackBar(SnackBar(content: Text('${l10n.errorGeneric}: $error')));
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
        ..showSnackBar(SnackBar(content: Text(l10n.quotationConvertedToOrder)));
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
        ..showSnackBar(SnackBar(content: Text('${l10n.errorGeneric}: $error')));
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
      builder: (context, claims) {
        return BlocBuilder<QuotationsCubit, ListViewState<Quotation>>(
          builder: (context, state) {
            final cubit = context.read<QuotationsCubit>();
            final canCreate = SalesClaimAccess.canOpenQuotationForm(claims);
            final canConfirm = SalesClaimAccess.canConfirmQuotation(claims);
            final canConvert =
                SalesClaimAccess.canConvertQuotationToOrder(claims);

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
              body: QuotationsPageBody(
                state: state,
                onRefresh: cubit.load,
                onLoadMore: cubit.loadMore,
                onConfirm: canConfirm
                    ? (item) =>
                        _confirmQuotation(context, cubit, item, l10n)
                    : null,
                onConvert: canConvert
                    ? (item) =>
                        _convertQuotation(context, cubit, item, l10n)
                    : null,
              ),
            );
          },
        );
      },
    );
  }
}
