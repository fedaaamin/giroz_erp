import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lead_prefill.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/add_quotation_sheet_state.dart';

Future<Quotation?> showAddQuotationSheet(
  BuildContext context, {
  QuotationLeadPrefill? leadPrefill,
  Quotation? initial,
}) {
  return showModalBottomSheet<Quotation>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) =>
        AddQuotationSheet(leadPrefill: leadPrefill, initial: initial),
  );
}

class AddQuotationSheet extends StatefulWidget {
  const AddQuotationSheet({super.key, this.leadPrefill, this.initial});

  final QuotationLeadPrefill? leadPrefill;
  final Quotation? initial;

  @override
  State<AddQuotationSheet> createState() => AddQuotationSheetState();
}
