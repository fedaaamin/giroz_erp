import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_ui.dart';

/// Select / deselect all stock lines control.
class InventorySelectAllRow extends StatelessWidget {
  const InventorySelectAllRow({
    super.key,
    required this.allSelected,
    required this.label,
    required this.onTap,
  });

  final bool allSelected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(TrackerUi.radiusSm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: allSelected
                    ? AppColors.accentGreen
                    : Colors.transparent,
                border: Border.all(
                  color: allSelected
                      ? AppColors.accentGreen
                      : AppColors.secondary,
                  width: 2,
                ),
              ),
              child: allSelected
                  ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
