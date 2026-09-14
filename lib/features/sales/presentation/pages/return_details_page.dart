import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/utils/list_view_state.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_return.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/returns_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/returns/return_details/return_details_view.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ReturnDetailsPage extends StatelessWidget {
  const ReturnDetailsPage({
    super.key,
    required this.returnId,
    this.onHome,
  });

  final String returnId;
  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<ReturnsCubit, ListViewState<SalesReturn>>(
      builder: (context, state) {
        final matches = state.items.where((e) => e.id == returnId);
        final salesReturn = matches.isEmpty ? null : matches.first;
        if (salesReturn == null) {
          return AppScaffoldBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                title: Text(l10n.returnDetails),
                backgroundColor: Colors.transparent,
              ),
              body: Center(child: Text(l10n.noResults)),
            ),
          );
        }

        return ReturnDetailsView(
          key: ValueKey('${salesReturn.id}_${salesReturn.status}'),
          salesReturn: salesReturn,
          onHome: onHome,
        );
      },
    );
  }
}
