import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class ReturnsSearchFilters {
  const ReturnsSearchFilters({
    this.customer,
    this.status,
    this.query = '',
  });

  final String? customer;
  final String? status;
  final String query;

  static const empty = ReturnsSearchFilters();
}

Future<ReturnsSearchFilters?> showReturnsSearchSheet({
  required BuildContext context,
  required ReturnsSearchFilters initial,
  List<String> customers = const [],
  List<String> statuses = const [],
}) {
  return showModalBottomSheet<ReturnsSearchFilters>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => _ReturnsSearchSheet(
      initial: initial,
      customers: customers,
      statuses: statuses,
    ),
  );
}

class _ReturnsSearchSheet extends StatefulWidget {
  const _ReturnsSearchSheet({
    required this.initial,
    required this.customers,
    required this.statuses,
  });

  final ReturnsSearchFilters initial;
  final List<String> customers;
  final List<String> statuses;

  @override
  State<_ReturnsSearchSheet> createState() => _ReturnsSearchSheetState();
}

class _ReturnsSearchSheetState extends State<_ReturnsSearchSheet> {
  String? _customer;
  String? _status;
  late final TextEditingController _queryCtrl;

  @override
  void initState() {
    super.initState();
    _customer = widget.initial.customer;
    _status = widget.initial.status;
    _queryCtrl = TextEditingController(text: widget.initial.query);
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
                          l10n.returnSearch,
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
                  DropdownButtonFormField<String?>(
                    initialValue: _customer,
                    decoration: fieldDeco(l10n.searchByCustomer),
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(l10n.searchByCustomer),
                      ),
                      ...widget.customers.map(
                        (c) => DropdownMenuItem(value: c, child: Text(c)),
                      ),
                    ],
                    onChanged: (v) => setState(() => _customer = v),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    initialValue: _status,
                    decoration: fieldDeco(l10n.searchByStatus),
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(l10n.searchByStatus),
                      ),
                      ...{
                        ...widget.statuses,
                        if (_status != null && _status!.trim().isNotEmpty)
                          _status!,
                      }.map(
                        (s) => DropdownMenuItem(value: s, child: Text(s)),
                      ),
                    ],
                    onChanged: (v) => setState(() => _status = v),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _queryCtrl,
                    decoration: fieldDeco(l10n.search).copyWith(
                      suffixIcon: const Icon(Icons.search_rounded),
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
                                ReturnsSearchFilters(
                                  customer: _customer,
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
                            child: Text(l10n.filter.toUpperCase()),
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
                                ReturnsSearchFilters.empty,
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
                            child: Text(l10n.reset.toUpperCase()),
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
