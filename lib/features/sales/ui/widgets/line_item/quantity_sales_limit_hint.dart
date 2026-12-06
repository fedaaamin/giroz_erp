import 'package:giroz_erp/features/sales/logic/sales_line_quantity_text.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

bool isQuantityOutsideSalesLimit({
  required String rawQuantity,
  double? minSalesLimit,
  double? maxSalesLimit,
}) {
  if (minSalesLimit == null && maxSalesLimit == null) return false;
  final quantity = double.tryParse(rawQuantity.trim());
  if (quantity == null) return false;
  if (minSalesLimit != null && quantity < minSalesLimit) return true;
  if (maxSalesLimit != null && quantity > maxSalesLimit) return true;
  return false;
}

String quantitySalesLimitMessage({
  required AppLocalizations l10n,
  double? minSalesLimit,
  double? maxSalesLimit,
}) {
  final minText = minSalesLimit == null
      ? null
      : formatSalesQuantity(minSalesLimit);
  final maxText = maxSalesLimit == null
      ? null
      : formatSalesQuantity(maxSalesLimit);
  if (minText != null && maxText != null) {
    return l10n.quantitySalesLimitRange(minText, maxText);
  }
  if (minText != null) return l10n.quantitySalesLimitMin(minText);
  return l10n.quantitySalesLimitMax(maxText!);
}
