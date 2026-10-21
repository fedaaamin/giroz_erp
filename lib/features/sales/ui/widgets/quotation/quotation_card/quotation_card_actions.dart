import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_card/quotation_card_actions_state.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';

class QuotationCardActions extends StatefulWidget {
  const QuotationCardActions({
    super.key,
    required this.quotation,
    this.onConfirm,
    this.onConvertToOrder,
  });

  final Quotation quotation;
  final Future<void> Function()? onConfirm;
  final Future<void> Function()? onConvertToOrder;

  @override
  State<QuotationCardActions> createState() => QuotationCardActionsState();
}
