import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotations_search_filters.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotations_search_sheet_state.dart';

Future<QuotationsSearchFilters?> showQuotationsSearchSheet({
  required BuildContext context,
  required QuotationsSearchFilters initial,
}) {
  return showModalBottomSheet<QuotationsSearchFilters>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => QuotationsSearchSheet(initial: initial),
  );
}

class QuotationsSearchSheet extends StatefulWidget {
  const QuotationsSearchSheet({super.key, required this.initial});

  final QuotationsSearchFilters initial;

  @override
  State<QuotationsSearchSheet> createState() => QuotationsSearchSheetState();
}
