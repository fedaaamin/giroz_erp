import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/return/sales_return.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/details/sales_details_field_deco.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_notes_card.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/return_details_customer.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/date/return_details_dates.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/design/return_details_header.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/return_details_lines.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/return_details_meta.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/return_details/return_details_money.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:giroz_erp/features/sales/data/models/return/return_line_item.dart';

class ReturnDetailsBody extends StatelessWidget {
  const ReturnDetailsBody({
    super.key,
    required this.salesReturn,
    required this.showAllItems,
    required this.onToggleItems,
    this.onEditItem,
    this.onDeleteItem,
  });

  final SalesReturn salesReturn;
  final bool showAllItems;
  final VoidCallback onToggleItems;
  final ValueChanged<ReturnLineItem>? onEditItem;
  final ValueChanged<ReturnLineItem>? onDeleteItem;

  bool _hasText(String? value) => value != null && value.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      children: [
        ReturnDetailsHeader(salesReturn: salesReturn),
        const SizedBox(height: 12),
        ReturnDetailsDates(salesReturn: salesReturn),
        const SizedBox(height: 16),
        ReturnDetailsCustomer(salesReturn: salesReturn),
        const SizedBox(height: 14),
        ReturnDetailsMeta(salesReturn: salesReturn),
        const SizedBox(height: 22),
        ReturnDetailsLines(
          salesReturn: salesReturn,
          showAllItems: showAllItems,
          onToggleItems: onToggleItems,
          onEditItem: onEditItem,
          onDeleteItem: onDeleteItem,
        ),
        if (_hasText(salesReturn.notes)) ...[
          const SizedBox(height: 10),
          SalesDetailsSectionLabel(l10n.additionalNotes),
          const SizedBox(height: 10),
          QuotationDetailsNotesCard(notes: salesReturn.notes!),
        ],
        const SizedBox(height: 14),
        ReturnDetailsMoney(salesReturn: salesReturn),
      ],
    );
  }
}
