import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/return/sales_return.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/design/return_action_label.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ReturnDetailsActions extends StatelessWidget {
  const ReturnDetailsActions({super.key, required this.salesReturn});

  final SalesReturn salesReturn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = <String>[
      if (salesReturn.canConfirm) l10n.confirm,
      if (salesReturn.canReceive) l10n.receive,
      if (salesReturn.canCancel) l10n.cancel,
      if (salesReturn.canDelete) l10n.delete,
    ];
    if (labels.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [for (final label in labels) ReturnActionLabel(label: label)],
    );
  }
}
