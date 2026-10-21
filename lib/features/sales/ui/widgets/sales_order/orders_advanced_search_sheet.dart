import 'package:flutter/material.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/order_filter_lookups.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/orders_advanced_filters.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/orders_advanced_search_form.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

export 'orders_advanced_filters.dart';

Future<OrdersAdvancedFilters?> showOrdersAdvancedSearchSheet({
  required BuildContext context,
  required OrdersAdvancedFilters initial,
}) {
  return showModalBottomSheet<OrdersAdvancedFilters>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (context) => OrdersAdvancedSearchSheet(initial: initial),
  );
}

class OrdersAdvancedSearchSheet extends StatefulWidget {
  const OrdersAdvancedSearchSheet({super.key, required this.initial});

  final OrdersAdvancedFilters initial;

  @override
  State<OrdersAdvancedSearchSheet> createState() =>
      _OrdersAdvancedSearchSheetState();
}

class _OrdersAdvancedSearchSheetState extends State<OrdersAdvancedSearchSheet> {
  String? _salesRep;
  String? _status;
  late final TextEditingController _queryCtrl;
  OrderFilterLookups _lookups = const OrderFilterLookups();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _salesRep = widget.initial.salesRep;
    _status = widget.initial.status;
    _queryCtrl = TextEditingController(text: widget.initial.query);
    _loadLookups();
  }

  Future<void> _loadLookups() async {
    try {
      final lookups = await sl<SalesRepository>().getOrderFilterLookups();
      if (!mounted) return;
      setState(() {
        _lookups = lookups;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  void _apply() {
    Navigator.pop(
      context,
      OrdersAdvancedFilters(
        salesRep: _salesRep,
        status: _status,
        query: _queryCtrl.text.trim(),
      ),
    );
  }

  void _reset() {
    Navigator.pop(context, OrdersAdvancedFilters.empty);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final surface = isDark ? scheme.surface : const Color(0xFFF8F9FF);

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Material(
            color: surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.advancedSearch,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? scheme.onSurface
                                : AppColors.onSurface,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: CircularProgressIndicator(),
                    )
                  else
                    OrdersAdvancedSearchForm(
                      salesPersons: _lookups.salesPersons,
                      statuses: _lookups.statuses,
                      salesRep: _salesRep,
                      status: _status,
                      queryCtrl: _queryCtrl,
                      onSalesRep: (v) => setState(() => _salesRep = v),
                      onStatus: (v) => setState(() => _status = v),
                      onApply: _apply,
                      onReset: _reset,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
