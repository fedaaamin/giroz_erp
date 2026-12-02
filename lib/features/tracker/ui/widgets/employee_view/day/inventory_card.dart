import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_ui.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/day/inventory_select_all_row.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/day/peach_badge.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/day/stock_row.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';

class InventoryCard extends StatelessWidget {
  const InventoryCard({
    super.key,
    required this.master,
    required this.isAr,
    required this.qty,
    required this.checked,
    required this.confirmed,
    required this.badge,
    required this.onCheck,
    required this.onSelectAll,
    required this.l10n,
  });

  final MasterData master;
  final bool isAr;
  final Map<String, TextEditingController> qty;
  final Set<String> checked;
  final bool confirmed;
  final String badge;
  final ValueChanged<String> onCheck;
  final VoidCallback onSelectAll;
  final TrackerL10n l10n;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final allSelected =
        master.load.lines.isNotEmpty &&
        checked.length == master.load.lines.length;
    return TrackerCard(
      soft: false,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        children: [
          Row(
            children: [
              TrackerUi.iconBubble(
                icon: Icons.inventory_2_rounded,
                color: AppColors.secondary,
                size: 36,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.inspectStock,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: isDark ? scheme.onSurface : AppColors.onSurface,
                  ),
                ),
              ),
              PeachBadge(badge),
            ],
          ),
          if (!confirmed) ...[
            const SizedBox(height: 10),
            InventorySelectAllRow(
              allSelected: allSelected,
              label: allSelected
                  ? l10n.deselectAllStock
                  : l10n.selectAllStock,
              onTap: onSelectAll,
            ),
          ],
          const SizedBox(height: 10),
          for (var i = 0; i < master.load.lines.length; i++) ...[
            if (i > 0) ...[
              const SizedBox(height: 6),
              Divider(
                height: 1,
                color: isDark
                    ? scheme.outlineVariant.withValues(alpha: 0.35)
                    : AppColors.outlineVariant.withValues(alpha: 0.7),
              ),
              const SizedBox(height: 10),
            ],
            StockRow(
              product: master
                  .product(master.load.lines[i].productId)
                  .label(isAr),
              expected: master.load.lines[i].qtyExpected,
              controller: qty[master.load.lines[i].productId]!,
              checked: checked.contains(master.load.lines[i].productId),
              locked: confirmed,
              onCheck: () => onCheck(master.load.lines[i].productId),
              l10n: l10n,
            ),
          ],
        ],
      ),
    );
  }
}
