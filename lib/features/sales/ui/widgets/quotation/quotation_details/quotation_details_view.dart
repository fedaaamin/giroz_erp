import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_view_state.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';

class QuotationDetailsView extends StatefulWidget {
  const QuotationDetailsView({
    super.key,
    required this.quotation,
    this.onHome,
    this.onQuotationUpdated,
  });

  final Quotation quotation;
  final VoidCallback? onHome;
  final ValueChanged<Quotation>? onQuotationUpdated;

  @override
  State<QuotationDetailsView> createState() => QuotationDetailsViewState();
}
