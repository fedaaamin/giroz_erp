import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_section_title.dart';

/// Van inventory lines of one rep.
class RepInventorySection extends StatelessWidget {
  const RepInventorySection({super.key, required this.inventory});

  final List<InventoryLineStat> inventory;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ManagerSectionTitle(l10n.empInventory),
        const SizedBox(height: 8),
        if (inventory.isEmpty)
          ManagerCard(
            child: Text(
              l10n.emptyInventory,
              style: TextStyle(color: TrackerColors.textMuted),
            ),
          )
        else
          for (final line in inventory)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ManagerCard(
                child: Row(
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      color: TrackerColors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        line.label(l10n.isAr),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      AppFormat.qty(line.qtySaleable),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: TrackerColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
