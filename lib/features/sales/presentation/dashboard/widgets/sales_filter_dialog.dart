import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_dashboard_filters.dart';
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
    final l10n = AppLocalizations.of(context);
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
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.secondary.withValues(alpha: 0.16),
                              AppColors.accentGreen.withValues(alpha: 0.12),
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.tune_rounded,
                          color: AppColors.secondary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.filterOptions,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                                color: isDark
                                    ? scheme.onSurface
                                    : AppColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.search,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.close,
                        style: IconButton.styleFrom(
                          backgroundColor: softFill,
                          foregroundColor: scheme.onSurfaceVariant,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded, size: 20),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SectionTitle(l10n.dateRangeType),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _DateChip(
                              label: l10n.all,
                              selected: _dateRangeType == null,
                              onTap: () =>
                                  setState(() => _dateRangeType = null),
                            ),
                            ...SalesDateRangeType.values.map(
                              (e) => _DateChip(
                                label: _dateLabel(l10n, e),
                                selected: _dateRangeType == e,
                                onTap: () =>
                                    setState(() => _dateRangeType = e),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        _SectionTitle(
                          l10n.crmSelectSalesPerson,
                          count: _salesPersons.length,
                        ),
                        const SizedBox(height: 10),
                        _SearchField(
                          controller: _salesPersonQuery,
                          hint: l10n.search,
                          fill: softFill,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 10),
                        _ChipGrid(
                          options: _filtered(
                            widget.salesPersons,
                            _salesPersonQuery.text,
                          ),
                          selected: _salesPersons,
                          emptyLabel: l10n.noResults,
                          onToggle: (name) => setState(() {
                            if (_salesPersons.contains(name)) {
                              _salesPersons.remove(name);
                            } else {
                              _salesPersons.add(name);
                            }
                          }),
                        ),
                        const SizedBox(height: 22),
                        _SectionTitle(
                          l10n.selectCustomers,
                          count: _customers.length,
                        ),
                        const SizedBox(height: 10),
                        _SearchField(
                          controller: _customerQuery,
                          hint: l10n.search,
                          fill: softFill,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 10),
                        _ChipGrid(
                          options:
                              _filtered(widget.customers, _customerQuery.text),
                          selected: _customers,
                          emptyLabel: l10n.noResults,
                          onToggle: (name) => setState(() {
                            if (_customers.contains(name)) {
                              _customers.remove(name);
                            } else {
                              _customers.add(name);
                            }
                          }),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  decoration: BoxDecoration(
                    color: surface,
                    border: Border(
                      top: BorderSide(
                        color: scheme.outlineVariant.withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _reset,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: scheme.onSurfaceVariant,
                            side: BorderSide(
                              color:
                                  scheme.outlineVariant.withValues(alpha: 0.9),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(l10n.reset),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: _apply,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            l10n.apply,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.count});

  final String text;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
            color: scheme.onSurface,
          ),
        ),
        if (count != null && count! > 0) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.secondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected
          ? AppColors.secondary
          : scheme.surfaceContainerHighest.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hint,
    required this.fill,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final Color fill;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: Icon(
          Icons.search_rounded,
          color: scheme.onSurfaceVariant,
        ),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
                icon: Icon(
                  Icons.cancel_rounded,
                  color: scheme.onSurfaceVariant,
                  size: 20,
                ),
              ),
        filled: true,
        fillColor: fill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: AppColors.secondary.withValues(alpha: 0.55),
            width: 1.4,
          ),
        ),
      ),
    );
  }
}

class _ChipGrid extends StatelessWidget {
  const _ChipGrid({
    required this.options,
    required this.selected,
    required this.emptyLabel,
    required this.onToggle,
  });

  final List<String> options;
  final Set<String> selected;
  final String emptyLabel;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (options.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          emptyLabel,
          style: TextStyle(
            color: scheme.onSurfaceVariant,
            fontSize: 13,
          ),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((name) {
        final isOn = selected.contains(name);
        return FilterChip(
          selected: isOn,
          showCheckmark: false,
          label: Text(name),
          avatar: Icon(
            isOn ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 18,
            color: isOn ? Colors.white : scheme.onSurfaceVariant,
          ),
          labelStyle: TextStyle(
            fontWeight: FontWeight.w600,
            color: isOn ? Colors.white : scheme.onSurface,
          ),
          selectedColor: AppColors.secondary,
          backgroundColor:
              scheme.surfaceContainerHighest.withValues(alpha: 0.45),
          side: BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(99),
          ),
          onSelected: (_) => onToggle(name),
        );
      }).toList(),
    );
  }
}
