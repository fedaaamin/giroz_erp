import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_dashboard_filters.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/dashboard/sales_filter_sheet_body.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/dashboard/sales_filter_sheet_footer.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/dashboard/sales_filter_sheet_header.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<SalesDashboardFilters?> showSalesFilterDialog({
  required BuildContext context,
  required SalesDashboardFilters initial,
  required List<String> salesPersons,
  required List<String> customers,
}) {
  return showModalBottomSheet<SalesDashboardFilters>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) => SalesFilterSheet(
      initial: initial,
      salesPersons: salesPersons,
      customers: customers,
    ),
  );
}

class SalesFilterSheet extends StatefulWidget {
  const SalesFilterSheet({
    super.key,
    required this.initial,
    required this.salesPersons,
    required this.customers,
  });

  final SalesDashboardFilters initial;
  final List<String> salesPersons;
  final List<String> customers;

  @override
  State<SalesFilterSheet> createState() => _SalesFilterSheetState();
}

class _SalesFilterSheetState extends State<SalesFilterSheet> {
  SalesDateRangeType? _dateRangeType;
  final Set<String> _salesPersons = {};
  final Set<String> _customers = {};
  final _salesPersonQuery = TextEditingController();
  final _customerQuery = TextEditingController();

  @override
  void initState() {
    super.initState();
    _dateRangeType = widget.initial.dateRangeType;
    _salesPersons.addAll(widget.initial.salesPersons);
    _customers.addAll(widget.initial.customers);
  }

  @override
  void dispose() {
    _salesPersonQuery.dispose();
    _customerQuery.dispose();
    super.dispose();
  }

  void _reset() {
    Navigator.of(context).pop(SalesDashboardFilters.empty);
  }

  void _apply() {
    Navigator.of(context).pop(
      SalesDashboardFilters(
        dateRangeType: _dateRangeType,
        salesPersons: _salesPersons.toList(growable: false),
        customers: _customers.toList(growable: false),
      ),
    );
  }

  String _dateLabel(AppLocalizations l10n, SalesDateRangeType type) {
    return switch (type) {
      SalesDateRangeType.thisMonth => l10n.dateRangeThisMonth,
      SalesDateRangeType.lastMonth => l10n.dateRangeLastMonth,
      SalesDateRangeType.thisQuarter => l10n.dateRangeThisQuarter,
      SalesDateRangeType.thisYear => l10n.dateRangeThisYear,
      SalesDateRangeType.lastYear => l10n.dateRangeLastYear,
      SalesDateRangeType.allTime => l10n.dateRangeAllTime,
    };
  }

  List<String> _filtered(List<String> source, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return source;
    return source.where((e) => e.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxH = MediaQuery.sizeOf(context).height * 0.88;

    final surface = isDark ? scheme.surface : Colors.white;
    final softFill = isDark
        ? scheme.surfaceContainerHighest.withValues(alpha: 0.45)
        : const Color(0xFFF4F6F9);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxH, maxWidth: 560),
          child: Material(
            color: surface,
            elevation: 0,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SalesFilterSheetHeader(softFill: softFill),
                Flexible(
                  child: SalesFilterSheetBody(
                    dateRangeType: _dateRangeType,
                    salesPersons: _salesPersons,
                    customers: _customers,
                    salesPersonQuery: _salesPersonQuery,
                    customerQuery: _customerQuery,
                    allSalesPersons: widget.salesPersons,
                    allCustomers: widget.customers,
                    softFill: softFill,
                    dateLabel: _dateLabel,
                    filtered: _filtered,
                    onDateRangeChanged: (value) =>
                        setState(() => _dateRangeType = value),
                    onSalesPersonQueryChanged: (_) => setState(() {}),
                    onCustomerQueryChanged: (_) => setState(() {}),
                    onSalesPersonToggle: (name) => setState(() {
                      if (_salesPersons.contains(name)) {
                        _salesPersons.remove(name);
                      } else {
                        _salesPersons.add(name);
                      }
                    }),
                    onCustomerToggle: (name) => setState(() {
                      if (_customers.contains(name)) {
                        _customers.remove(name);
                      } else {
                        _customers.add(name);
                      }
                    }),
                  ),
                ),
                SalesFilterSheetFooter(
                  surface: surface,
                  onReset: _reset,
                  onApply: _apply,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
