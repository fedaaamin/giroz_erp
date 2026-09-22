import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/sales_analytics_state.dart';

class SalesRankingModeToggle extends StatelessWidget {
  const SalesRankingModeToggle({
    super.key,
    required this.mode,
    required this.onChanged,
    required this.customersLabel,
    required this.teamsLabel,
  });

  final SalesRankingMode mode;
  final ValueChanged<SalesRankingMode> onChanged;
  final String customersLabel;
  final String teamsLabel;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.06)
            : const Color(0xFFF0F3FA),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          SalesRankingToggleChip(
            label: customersLabel,
            selected: mode == SalesRankingMode.customers,
            onTap: () => onChanged(SalesRankingMode.customers),
          ),
          SalesRankingToggleChip(
            label: teamsLabel,
            selected: mode == SalesRankingMode.teams,
            onTap: () => onChanged(SalesRankingMode.teams),
          ),
        ],
      ),
    );
  }
}

class SalesRankingToggleChip extends StatelessWidget {
  const SalesRankingToggleChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.secondary.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected
                  ? AppColors.secondary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
