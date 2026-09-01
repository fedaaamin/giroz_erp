import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/dashboard/domain/entities/dashboard_home_module.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<void> showWidgetMenuBottomSheet({
  required BuildContext context,
  required List<DashboardWidgetType> initialSelected,
  required ValueChanged<List<DashboardWidgetType>> onSave,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return WidgetMenuBottomSheet(
        initialSelected: initialSelected,
        onSave: onSave,
      );
    },
  );
}

class WidgetMenuBottomSheet extends StatefulWidget {
  const WidgetMenuBottomSheet({
    super.key,
    required this.initialSelected,
    required this.onSave,
  });

  final List<DashboardWidgetType> initialSelected;
  final ValueChanged<List<DashboardWidgetType>> onSave;

  @override
  State<WidgetMenuBottomSheet> createState() => _WidgetMenuBottomSheetState();
}

class _WidgetMenuBottomSheetState extends State<WidgetMenuBottomSheet> {
  static const _headerTint = Color(0xFFE8F0FE);
  static const _chipBlue = Color(0xFF2F6BFF);

  late final Set<DashboardWidgetType> _selected;
  late final List<DashboardWidgetType> _order;
  late final Set<DashboardWidgetCategory> _expanded;

  @override
  void initState() {
    super.initState();
    final limited = widget.initialSelected
        .take(DashboardWidgetType.maxFavorites)
        .toList(growable: false);
    _order = List<DashboardWidgetType>.from(limited);
    _selected = Set<DashboardWidgetType>.from(limited);
    _expanded = {DashboardHomeModule.all.first.widgetCategory};
  }

  void _toggle(DashboardWidgetType type) {
    if (_selected.contains(type)) {
      setState(() {
        _selected.remove(type);
        _order.remove(type);
      });
      return;
    }
    if (_selected.length >= DashboardWidgetType.maxFavorites) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              l10n.favoriteWidgetsMax(DashboardWidgetType.maxFavorites),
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

  void _toggleCategory(DashboardWidgetCategory category) {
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
        .take(DashboardWidgetType.maxFavorites)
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
    final sheetColor = isDark ? scheme.surface : Colors.white;
    final headerTint = isDark
        ? AppColors.secondary.withValues(alpha: 0.18)
        : _headerTint;

    // Same order / modules as home [DashboardModulesGrid].
    final categories = [
      for (final module in DashboardHomeModule.all)
        (module.widgetCategory, module.customizeCategoryLabel(l10n)),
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
                        l10n.widgetMenu,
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
                        types: DashboardWidgetType.forCategory(entry.$1),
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
  final List<DashboardWidgetType> types;
  final bool expanded;
  final Set<DashboardWidgetType> selected;
  final Color headerTint;
  final Color chipBlue;
  final VoidCallback onHeaderTap;
  final ValueChanged<DashboardWidgetType> onToggle;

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
                return _WidgetChip(
                  label: dashboardWidgetLabel(context, type),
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

class _WidgetChip extends StatelessWidget {
  const _WidgetChip({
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

String dashboardWidgetLabel(BuildContext context, DashboardWidgetType type) {
  final l10n = AppLocalizations.of(context);
  return switch (type) {
    DashboardWidgetType.salesNetPerformance => l10n.widgetSalesNetPerformance,
    DashboardWidgetType.salesQuotationsByStatus =>
        l10n.widgetSalesQuotationsByStatus,
    DashboardWidgetType.salesOrdersByStatus => l10n.widgetSalesOrdersByStatus,
    DashboardWidgetType.salesTopCustomers => l10n.widgetSalesTopCustomers,
    DashboardWidgetType.salesPerformanceRankings =>
        l10n.widgetSalesPerformanceRankings,
    DashboardWidgetType.targetedKpi => l10n.widgetTargetedKpi,
    DashboardWidgetType.closedKpi => l10n.widgetClosedKpi,
    DashboardWidgetType.pipelineKpi => l10n.widgetPipelineKpi,
    DashboardWidgetType.rateKpi => l10n.widgetRateKpi,
    DashboardWidgetType.salesStagesRadial => l10n.widgetSalesStagesRadial,
    DashboardWidgetType.campaignPerformance => l10n.crmCampaignPerformance,
    DashboardWidgetType.revenueWinRatio => l10n.crmRevenueWinRatio,
    DashboardWidgetType.projectOverview => l10n.widgetProjectOverview,
    DashboardWidgetType.totalTasks => l10n.totalTasks,
    DashboardWidgetType.taskStatus => l10n.widgetTaskStatus,
    DashboardWidgetType.priorityMatrix => l10n.widgetPriorityMatrix,
    DashboardWidgetType.attendanceGauge => l10n.widgetAttendanceGauge,
    DashboardWidgetType.payrollSummary => l10n.widgetPayrollSummary,
    DashboardWidgetType.totalEmployees => l10n.widgetTotalEmployees,
    DashboardWidgetType.payrollByDepartment => l10n.widgetPayrollByDepartment,
    DashboardWidgetType.employeeDistribution => l10n.widgetEmployeeDistribution,
    DashboardWidgetType.leaveRequests => l10n.leaveRequests,
    DashboardWidgetType.payslipAnalysis => l10n.widgetPayslipAnalysis,
  };
}

String favoriteWidgetLabel(BuildContext context, DashboardWidgetType type) =>
    dashboardWidgetLabel(context, type);
