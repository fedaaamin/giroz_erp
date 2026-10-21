import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/return/sales_return.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/return_details_address.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ReturnDetailsAddresses extends StatelessWidget {
  const ReturnDetailsAddresses({super.key, required this.salesReturn});

  final SalesReturn salesReturn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (salesReturn.billingAddress != null)
          ReturnDetailsAddress(
            label: l10n.billingAddress,
            value: salesReturn.billingAddress!,
          ),
        if (salesReturn.shippingAddress != null)
          ReturnDetailsAddress(
            label: l10n.shippingAddress,
            value: salesReturn.shippingAddress!,
          ),
      ],
    );
  }
}
