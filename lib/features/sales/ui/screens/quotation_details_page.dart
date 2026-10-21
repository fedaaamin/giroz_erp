import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/screens/quotation_details_page_state.dart';

class QuotationDetailsPage extends StatefulWidget {
  const QuotationDetailsPage({
    super.key,
    required this.quotationId,
    this.onHome,
  });

  final String quotationId;
  final VoidCallback? onHome;

  @override
  State<QuotationDetailsPage> createState() => QuotationDetailsPageState();
}
