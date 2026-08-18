import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/settings/domain/favorite_dashboard_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<void> showQuickActionMenuBottomSheet({
  required BuildContext context,
  required List<QuickActionType> initialSelected,
  required ValueChanged<List<QuickActionType>> onSave,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return QuickActionMenuBottomSheet(
        initialSelected: initialSelected,
        onSave: onSave,
      );
    },
  );
}

class QuickActionMenuBottomSheet extends StatefulWidget {
  const QuickActionMenuBottomSheet({
    super.key,
    required this.initialSelected,
    required this.onSave,
  });

  final List<QuickActionType> initialSelected;
  final ValueChanged<List<QuickActionType>> onSave;

  @override
  State<QuickActionMenuBottomSheet> createState() =>
      _QuickActionMenuBottomSheetState();
}

class _QuickActionMenuBottomSheetState
    extends State<QuickActionMenuBottomSheet> {
  static const _headerTint = Color(0xFFE8F0FE);
  static const _chipBlue = Color(0xFF2F6BFF);

  late final Set<QuickActionType> _selected;
  late final List<QuickActionType> _order;
  late final Set<QuickActionCategory> _expanded;

  @override
  void initState() {
    super.initState();
    final limited = widget.initialSelected
        .take(QuickActionType.maxFavorites)
        .toList(growable: false);
    _order = List<QuickActionType>.from(limited);
    _selected = Set<QuickActionType>.from(limited);
    _expanded = {QuickActionCategory.crm};
  }

  void _toggle(QuickActionType type) {
    if (_selected.contains(type)) {
      setState(() {
        _selected.remove(type);
        _order.remove(type);
      });
      return;
    }
    if (_selected.length >= QuickActionType.maxFavorites) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              l10n.quickActionsMax(QuickActionType.maxFavorites),
            ),
          ),
        );
      return;
    }
    setState(() {
      _selected.add(type);
      _order.add(type);
    });
  }

  void _toggleCategory(QuickActionCategory category) {
    setState(() {
      if (_expanded.contains(category)) {
        _expanded.remove(category);
      } else {
        _expanded.add(category);
      }
    });
  }

  void _save() {
    final result = _order
        .where(_selected.contains)
        .take(QuickActionType.maxFavorites)
        .toList(growable: false);
    widget.onSave(result);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final sheetColor =
        isDark ? scheme.surface : scheme.surfaceContainerLowest;
    final headerTint = isDark
        ? AppColors.secondary.withValues(alpha: 0.18)
        : _headerTint;

    final categories = <(QuickActionCategory, String)>[
      (QuickActionCategory.crm, l10n.crm),
      (QuickActionCategory.sales, l10n.sales),
      (QuickActionCategory.hr, l10n.hr),
      (QuickActionCategory.taskManagement, l10n.taskManager),
    ];

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: sheetColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.quickActionMenu,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.close_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  children: [
                    for (final entry in categories) ...[
                      _CategoryAccordion(
                        title: entry.$2,
                        types: QuickActionType.forCategory(entry.$1),
                        expanded: _expanded.contains(entry.$1),
                        selected: _selected,
                        headerTint: headerTint,
                        chipBlue: _chipBlue,
                        onHeaderTap: () => _toggleCategory(entry.$1),
                        onToggle: _toggle,
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + bottomInset),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.primary,
                      foregroundColor: scheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      l10n.saveChanges,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CategoryAccordion extends StatelessWidget {
  const _CategoryAccordion({
    required this.title,
    required this.types,
    required this.expanded,
    required this.selected,
    required this.headerTint,
    required this.chipBlue,
    required this.onHeaderTap,
    required this.onToggle,
  });

  final String title;
  final List<QuickActionType> types;
  final bool expanded;
  final Set<QuickActionType> selected;
  final Color headerTint;
  final Color chipBlue;
  final VoidCallback onHeaderTap;
  final ValueChanged<QuickActionType> onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: headerTint,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onHeaderTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.chevron_right_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox(width: double.infinity),
          secondChild: Padding(
            padding: const EdgeInsets.fromLTRB(2, 12, 2, 4),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: types.map((type) {
                final isOn = selected.contains(type);
                return _ActionChip(
                  label: quickActionLabel(context, type),
                  selected: isOn,
                  chipBlue: chipBlue,
                  isDark: isDark,
                  onTap: () => onToggle(type),
                );
              }).toList(),
            ),
          ),
          crossFadeState:
              expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 200),
        ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.label,
    required this.selected,
    required this.chipBlue,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color chipBlue;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: selected
          ? chipBlue
          : (isDark ? scheme.surfaceContainerHigh : Colors.white),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minWidth: 140),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? chipBlue
                  : scheme.outlineVariant.withValues(alpha: 0.85),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

String quickActionLabel(BuildContext context, QuickActionType type) {
  final l10n = AppLocalizations.of(context);
  return switch (type) {
    QuickActionType.crmDashboard => l10n.dashboard,
    QuickActionType.crmLeads => l10n.leads,
    QuickActionType.crmDeletedLeads => l10n.crmNavDeletedLeads,
    QuickActionType.crmTickets => l10n.crmNavTickets,
    QuickActionType.crmFeedback => l10n.crmNavFeedback,
    QuickActionType.newLead => l10n.newLead,
    QuickActionType.salesDashboard => l10n.dashboard,
    QuickActionType.quotations => l10n.quotes,
    QuickActionType.salesOrders => l10n.orders,
    QuickActionType.deliveries => l10n.logistics,
    QuickActionType.returns => l10n.returns,
    QuickActionType.newSalesOrder => l10n.addNewSalesOrder,
    QuickActionType.hrDashboard => l10n.dashboard,
    QuickActionType.employees => l10n.employees,
    QuickActionType.attendance => l10n.attendance,
    QuickActionType.kpi => l10n.payroll,
    QuickActionType.hrRequests => l10n.leaveRequests,
    QuickActionType.allTasks =>
      Localizations.localeOf(context).languageCode == 'ar'
          ? 'كل المهام'
          : 'All Tasks',
    QuickActionType.kanban =>
      Localizations.localeOf(context).languageCode == 'ar'
          ? 'كانبان'
          : 'Kanban',
    QuickActionType.calendar =>
      Localizations.localeOf(context).languageCode == 'ar'
          ? 'التقويم'
          : 'Calendar',
    QuickActionType.taskDashboard => l10n.dashboard,
    QuickActionType.newTask => l10n.newTask,
  };
}
