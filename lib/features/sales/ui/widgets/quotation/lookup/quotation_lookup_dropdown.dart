import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_page.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown_result.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown_state.dart';

typedef QuotationLookupPageLoader =
    Future<QuotationLookupPage> Function(int nextPage);

class QuotationLookupDropdown extends StatefulWidget {
  const QuotationLookupDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.items,
    required this.pageNumber,
    required this.hasNextPage,
    required this.loadPage,
    required this.onSelected,
    this.onPageLoaded,
    this.selectedId,
    this.valueLabel,
    this.enabled = true,
    this.menuMaxHeight = 240,
    this.useTallestSide = false,
    this.rootOverlay = false,
    this.searchable = false,
    this.searchHint = '',
    this.createLabel,
    this.onCreate,
  });

  final String label;
  final String hint;
  final List<QuotationLookupOption> items;
  final int pageNumber;
  final bool hasNextPage;
  final QuotationLookupPageLoader loadPage;
  final ValueChanged<QuotationLookupDropdownResult> onSelected;
  final ValueChanged<QuotationLookupDropdownResult>? onPageLoaded;
  final String? selectedId;
  final String? valueLabel;
  final bool enabled;
  final double menuMaxHeight;
  final bool useTallestSide;
  final bool rootOverlay;
  final bool searchable;
  final String searchHint;
  final String? createLabel;
  final VoidCallback? onCreate;

  @override
  State<QuotationLookupDropdown> createState() =>
      QuotationLookupDropdownState();
}
