import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';
import 'package:giroz_erp/features/sales/logic/cubit/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/ui/screens/quotation/quotation_details_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_load_more_list.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_card/quotation_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationsPageBody extends StatelessWidget {
  const QuotationsPageBody({
    super.key,
    required this.state,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onConfirm,
    required this.onConvert,
  });

  final ListViewState<Quotation> state;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final void Function(Quotation item)? onConfirm;
  final void Function(Quotation item)? onConvert;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
              onPressed: () {
                onRefresh();
              },
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }

    if (state.visibleItems.isEmpty) {
      return AppPullRefresh(
        onRefresh: onRefresh,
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

    final cubit = context.read<QuotationsCubit>();
    return SalesLoadMoreList(
      onRefresh: onRefresh,
      onNearEnd: onLoadMore,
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
          onConfirm: item.canConfirm && onConfirm != null
              ? () async => onConfirm!(item)
              : null,
          onConvertToOrder: item.canConvertToOrder && onConvert != null
              ? () async => onConvert!(item)
              : null,
        );
      },
    );
  }
}
