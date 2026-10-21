import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_money_section.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_panel_card.dart';
import 'package:intl/intl.dart';

class QuotationDetailsMoneyCard extends StatelessWidget {
  const QuotationDetailsMoneyCard({super.key, required this.quotation});

  final Quotation quotation;

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat('#,##0.00');

    return QuotationDetailsPanelCard(
      child: QuotationDetailsMoneySection(
        quotation: quotation,
        money: money,
      ),
    );
  }
}
