import 'package:flutter/material.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/order_filter_lookups.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/orders_advanced_search_dropdown.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class QuotationsSearchFilters {
  const QuotationsSearchFilters({
    this.associatedBy,
    this.status,
    this.query = '',
  });

  final String? associatedBy;
  final String? status;
  final String query;

  static const empty = QuotationsSearchFilters();
}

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
    builder: (_) => _QuotationsSearchSheet(initial: initial),
  );
}

class _QuotationsSearchSheet extends StatefulWidget {
  const _QuotationsSearchSheet({required this.initial});

  final QuotationsSearchFilters initial;

  @override
  State<_QuotationsSearchSheet> createState() => _QuotationsSearchSheetState();
}

class _QuotationsSearchSheetState extends State<_QuotationsSearchSheet> {
  String? _user;
  String? _status;
  late final TextEditingController _queryCtrl;
  OrderFilterLookups _lookups = const OrderFilterLookups();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _user = widget.initial.associatedBy;
    _status = widget.initial.status;
    _queryCtrl = TextEditingController(text: widget.initial.query);
    _loadLookups();
  }

  Future<void> _loadLookups() async {
    try {
      final lookups = await sl<SalesRepository>().getQuotationFilterLookups();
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final surface = isDark ? scheme.surface : const Color(0xFFF9F9FF);

    InputDecoration fieldDeco(String hint) => InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: isDark ? scheme.surfaceContainerLowest : Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          isDense: true,
          constraints: const BoxConstraints(minHeight: 56),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        );

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Material(
            color: surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: scheme.outlineVariant.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.quotationSearch,
                          style: TextStyle(
                            fontSize: 22,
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
                  const SizedBox(height: 12),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: CircularProgressIndicator(),
                    )
                  else ...[
                    OrdersAdvancedSearchDropdown<String?>(
                      value: _user,
                      hint: l10n.selectAllUsers,
                      decoration: fieldDeco(l10n.selectAllUsers),
                      items: _filterNameItems(
                        _lookups.salesPersons,
                        l10n.selectAllUsers,
                        _user,
                      ),
                      onChanged: (v) => setState(() => _user = v),
                    ),
                    const SizedBox(height: 12),
                    OrdersAdvancedSearchDropdown<String?>(
                      value: _status,
                      hint: l10n.searchByStatus,
                      decoration: fieldDeco(l10n.searchByStatus),
                      items: _filterNameItems(
                        _lookups.statuses,
                        l10n.searchByStatus,
                        _status,
                      ),
                      onChanged: (v) => setState(() => _status = v),
                    ),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 56,
                    child: TextField(
                      controller: _queryCtrl,
                      decoration: fieldDeco(l10n.search).copyWith(
                        suffixIcon: const Icon(Icons.search_rounded),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: FilledButton(
                            onPressed: () {
                              Navigator.pop(
                                context,
                                QuotationsSearchFilters(
                                  associatedBy: _user,
                                  status: _status,
                                  query: _queryCtrl.text.trim(),
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.secondary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              l10n.filter.toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: FilledButton(
                            onPressed: () {
                              Navigator.pop(
                                context,
                                QuotationsSearchFilters.empty,
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: isDark
                                  ? scheme.surfaceContainerHigh
                                  : const Color(0xFFE9E7EF),
                              foregroundColor: scheme.onSurface,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              l10n.reset.toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: MediaQuery.paddingOf(context).bottom + 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

List<DropdownMenuItem<String?>> _filterNameItems(
  List<QuotationLookupOption> options,
  String allLabel,
  String? selected,
) {
  final names = <String>[];
  final seen = <String>{};
  void addName(String? name) {
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty || !seen.add(trimmed)) return;
    names.add(trimmed);
  }

  addName(selected);
  for (final option in options) {
    addName(option.name);
  }

  return [
    DropdownMenuItem(
      value: null,
      child: Text(allLabel, overflow: TextOverflow.ellipsis),
    ),
    for (final name in names)
      DropdownMenuItem(
        value: name,
        child: Text(name, overflow: TextOverflow.ellipsis),
      ),
  ];
}
