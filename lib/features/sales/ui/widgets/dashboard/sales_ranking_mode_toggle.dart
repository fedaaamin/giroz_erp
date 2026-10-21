import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/logic/cubit/sales_analytics_state.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/sales_ranking_toggle_chip.dart';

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
