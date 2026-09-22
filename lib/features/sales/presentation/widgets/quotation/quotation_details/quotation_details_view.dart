import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/sales/domain/entities/quotation.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_details_app_bar.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_details_bottom_bar.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/quotation/quotation_details/quotation_details_body.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationDetailsView extends StatelessWidget {
  const QuotationDetailsView({
    super.key,
    required this.quotation,
    this.onHome,
  });

  final Quotation quotation;
  final VoidCallback? onHome;

  Future<void> _save(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    await context.read<QuotationsCubit>().update(quotation);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.quotationSaved)));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            SalesDetailsAppBar(
              title: l10n.quotationDetails,
              onHome: onHome,
              homeTooltip: l10n.home,
            ),
            Expanded(child: QuotationDetailsBody(quotation: quotation)),
          ],
        ),
        bottomNavigationBar: SalesDetailsBottomBar(
          discardLabel: l10n.discard,
          saveLabel: l10n.saveQuotation,
          onSave: () => _save(context),
        ),
      ),
    );
  }
}
