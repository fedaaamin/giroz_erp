import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/utils/list_view_state.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/sales/domain/entities/quotation.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/quotation/quotation_details/quotation_details_view.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationDetailsPage extends StatelessWidget {
  const QuotationDetailsPage({
    super.key,
    required this.quotationId,
    this.onHome,
  });

  final String quotationId;
  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<QuotationsCubit, ListViewState<Quotation>>(
      builder: (context, state) {
        final matches = state.items.where((e) => e.id == quotationId);
        final quotation = matches.isEmpty ? null : matches.first;
        if (quotation == null) {
          return AppScaffoldBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                title: Text(l10n.quotationDetails),
                backgroundColor: Colors.transparent,
              ),
              body: Center(child: Text(l10n.noResults)),
            ),
          );
        }

        return QuotationDetailsView(
          quotation: quotation,
          onHome: onHome,
        );
      },
    );
  }
}
