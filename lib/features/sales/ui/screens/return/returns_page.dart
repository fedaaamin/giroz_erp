import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/sales/data/models/return/sales_return.dart';
import 'package:giroz_erp/features/sales/logic/cubit/returns_cubit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/add_return/add_return_sheet.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/returns_page_body.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/search/returns_search_filters.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/search/returns_search_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ReturnsPage extends StatelessWidget {
  const ReturnsPage({super.key});

  static Future<void> openSearch(BuildContext context) async {
    final cubit = context.read<ReturnsCubit>();
    final state = cubit.state;
    final result = await showReturnsSearchSheet(
      context: context,
      initial: ReturnsSearchFilters(
        status: state.statusFilter,
        query: state.query,
      ),
    );
    if (result == null || !context.mounted) return;
    if (result.query.isEmpty && result.status == null) {
      cubit.resetFilters();
    } else {
      cubit.applyFilters(query: result.query, status: result.status);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<ClaimsCubit, ClaimsState>(
      builder: (context, claims) {
        return BlocBuilder<ReturnsCubit, ListViewState<SalesReturn>>(
          builder: (context, state) {
            final cubit = context.read<ReturnsCubit>();
            final canCreate = SalesClaimAccess.canOpenReturnForm(claims);

            return Scaffold(
              backgroundColor: Colors.transparent,
              floatingActionButton: canCreate
                  ? FloatingActionButton(
                      heroTag: null,
                      onPressed: () async {
                        final saved = await showAddReturnSheet(context);
                        if (saved != true || !context.mounted) return;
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
                    )
                  : null,
              body: ReturnsPageBody(
                state: state,
                onRefresh: cubit.load,
                onLoadMore: cubit.loadMore,
              ),
            );
          },
        );
      },
    );
  }
}
