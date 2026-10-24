import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/sales_dashboard_filters.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_page.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/filter/sales_filter_sheet_content.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/filter/sales_filter_sheet_footer.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/filter/sales_filter_sheet_header.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown_result.dart';

Future<SalesDashboardFilters?> showSalesFilterDialog({
  required BuildContext context,
  required SalesDashboardFilters initial,
}) {
  return showModalBottomSheet<SalesDashboardFilters>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) => SalesFilterSheet(initial: initial),
  );
}

class SalesFilterSheet extends StatefulWidget {
  const SalesFilterSheet({super.key, required this.initial});

  final SalesDashboardFilters initial;

  @override
  State<SalesFilterSheet> createState() => _SalesFilterSheetState();
}

class _SalesFilterSheetState extends State<SalesFilterSheet> {
  DashboardFilterLookups _lookups = const DashboardFilterLookups();
  List<QuotationLookupOption> _customers = const [];
  int _customersPageNumber = 1;
  bool _customersHasNextPage = false;
  bool _loading = true;
  String? _datePresetKey;
  String? _userId;
  String? _customerId;
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _datePresetKey = initial.datePresetKey;
    _userId = initial.userId;
    _customerId = initial.customerId;
    _fromDate = initial.fromDate;
    _toDate = initial.toDate;
    _loadLookups();
  }

  Future<void> _loadLookups() async {
    try {
      final repo = sl<SalesRepository>();
      final lookupsFuture = repo.getDashboardFilterLookups();
      final customersFuture = repo.getDashboardCustomers();
      final lookups = await lookupsFuture;
      final customers = await customersFuture;
      if (!mounted) return;
      setState(() {
        _lookups = lookups;
        _customers = customers.items;
        _customersPageNumber = customers.pageNumber;
        _customersHasNextPage = customers.hasNextPage;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showError(error);
    }
  }

  Future<QuotationLookupPage> _loadCustomersPage(int nextPage) {
    return sl<SalesRepository>().getDashboardCustomers(pageNumber: nextPage);
  }

  void _onCustomersPageLoaded(QuotationLookupDropdownResult result) {
    setState(() {
      _customers = [
        for (final customer in result.items)
          if (customer.id.trim().isNotEmpty) customer,
      ];
      _customersPageNumber = result.pageNumber;
      _customersHasNextPage = result.hasNextPage;
    });
  }

  void _showError(Object error) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$error')));
  }

  void _reset() {
    Navigator.of(context).pop(SalesDashboardFilters.empty);
  }

  void _apply() {
    Navigator.of(context).pop(
      SalesDashboardFilters(
        datePresetKey: _datePresetKey,
        datePresetLabel: _presetLabel(),
        userId: _userId,
        userName: _nameFor(_lookups.users, _userId),
        customerId: _customerId,
        customerName: _nameFor(_customers, _customerId),
        fromDate: _lookups.supportsCustomDateRange ? _fromDate : null,
        toDate: _lookups.supportsCustomDateRange ? _toDate : null,
      ),
    );
  }

  String? _presetLabel() {
    final key = _datePresetKey?.trim() ?? '';
    if (key.isEmpty) return null;
    for (final preset in _lookups.datePresets) {
      if (preset.key.toLowerCase() == key.toLowerCase()) {
        final label = preset.label.trim();
        return label.isEmpty ? null : label;
      }
    }
    return null;
  }

  String? _nameFor(List<QuotationLookupOption> options, String? id) {
    if (id == null || id.isEmpty) return null;
    for (final option in options) {
      if (option.id == id) return option.name;
    }
    return null;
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
                  child: SalesFilterSheetContent(
                    loading: _loading,
                    lookups: _lookups,
                    customers: _customers,
                    customersPageNumber: _customersPageNumber,
                    customersHasNextPage: _customersHasNextPage,
                    loadCustomersPage: _loadCustomersPage,
                    customerName: _nameFor(_customers, _customerId),
                    datePresetKey: _datePresetKey,
                    userId: _userId,
                    customerId: _customerId,
                    fromDate: _fromDate,
                    toDate: _toDate,
                    softFill: softFill,
                    onDatePresetChanged: (value) =>
                        setState(() => _datePresetKey = value),
                    onUserChanged: (value) => setState(() => _userId = value),
                    onCustomerChanged: (value) =>
                        setState(() => _customerId = value),
                    onCustomersPageLoaded: _onCustomersPageLoaded,
                    onFromDateChanged: (value) =>
                        setState(() => _fromDate = value),
                    onToDateChanged: (value) => setState(() => _toDate = value),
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
