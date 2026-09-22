import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/settings/domain/favorite_dashboard_type.dart';
import 'package:giroz_erp/features/settings/presentation/widgets/quick_action_menu_category_accordion.dart';
import 'package:giroz_erp/features/settings/presentation/widgets/quick_action_menu_sheet_header.dart';
import 'package:giroz_erp/features/settings/presentation/widgets/quick_action_menu_sheet_save_bar.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

export 'package:giroz_erp/features/settings/presentation/widgets/quick_action_labels.dart';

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
              QuickActionMenuSheetHeader(
                title: l10n.quickActionMenu,
                onClose: () => Navigator.pop(context),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  children: [
                    for (final entry in categories) ...[
                      QuickActionMenuCategoryAccordion(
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
              QuickActionMenuSheetSaveBar(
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
