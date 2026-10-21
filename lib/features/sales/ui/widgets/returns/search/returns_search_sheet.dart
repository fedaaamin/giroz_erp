import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/search/returns_search_filters.dart';
import 'package:giroz_erp/features/sales/ui/widgets/returns/search/returns_search_sheet_state.dart';

Future<ReturnsSearchFilters?> showReturnsSearchSheet({
  required BuildContext context,
  required ReturnsSearchFilters initial,
}) {
  return showModalBottomSheet<ReturnsSearchFilters>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => ReturnsSearchSheet(initial: initial),
  );
}

class ReturnsSearchSheet extends StatefulWidget {
  const ReturnsSearchSheet({super.key, required this.initial});

  final ReturnsSearchFilters initial;

  @override
  State<ReturnsSearchSheet> createState() => ReturnsSearchSheetState();
}
