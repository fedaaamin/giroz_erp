import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/features/dashboard/data/models/dashboard_home_module.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/widget_menu_category_accordion.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/widget_menu_sheet_header.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/widget_menu_sheet_save_bar.dart';
import 'package:giroz_erp/features/settings/data/models/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

export 'package:giroz_erp/features/dashboard/ui/widgets/dashboard_widget_labels.dart';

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
    final companyModules = context.watch<CompanyConfigCubit>().state.modules;
    final claims = context.watch<ClaimsCubit>().state;
    final categories = [
      for (final module in DashboardHomeModule.all)
        if (module.isEnabled(companyModules, claims))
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
              WidgetMenuSheetHeader(
                title: l10n.widgetMenu,
                onClose: () => Navigator.pop(context),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  children: [
                    for (final entry in categories) ...[
                      WidgetMenuCategoryAccordion(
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
              WidgetMenuSheetSaveBar(
                label: l10n.saveChanges,
                bottomInset: bottomInset,
                onSave: _save,
              ),
            ],
          ),
        );
      },
    );
  }
}
