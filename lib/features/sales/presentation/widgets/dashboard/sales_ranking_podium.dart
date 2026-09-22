import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_dashboard.dart';
import 'package:intl/intl.dart';

class SalesRankingPodium extends StatelessWidget {
  const SalesRankingPodium({
    super.key,
    required this.entries,
    required this.moneyFmt,
    required this.onTap,
  });

  final List<SalesRankingEntry> entries;
  final NumberFormat moneyFmt;
  final ValueChanged<SalesRankingEntry> onTap;

  SalesRankingEntry _byRank(int rank) =>
      entries.firstWhere((e) => e.rank == rank);

  @override
  Widget build(BuildContext context) {
    final first = _byRank(1);
    final second = _byRank(2);
    final third = _byRank(3);

    return SizedBox(
      height: 210,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: SalesRankingPodiumColumn(
              entry: second,
              moneyFmt: moneyFmt,
              barHeight: 72,
              medalColor: const Color(0xFF9E9E9E),
              onTap: () => onTap(second),
            ),
          ),
          Expanded(
            child: SalesRankingPodiumColumn(
              entry: first,
              moneyFmt: moneyFmt,
              barHeight: 100,
              medalColor: const Color(0xFFFFC107),
              highlight: true,
              onTap: () => onTap(first),
            ),
          ),
          Expanded(
            child: SalesRankingPodiumColumn(
              entry: third,
              moneyFmt: moneyFmt,
              barHeight: 56,
              medalColor: const Color(0xFFCD7F32),
              onTap: () => onTap(third),
            ),
          ),
        ],
      ),
    );
  }
}

class SalesRankingPodiumColumn extends StatelessWidget {
  const SalesRankingPodiumColumn({
    super.key,
    required this.entry,
    required this.moneyFmt,
    required this.barHeight,
    required this.medalColor,
    required this.onTap,
    this.highlight = false,
  });

  final SalesRankingEntry entry;
  final NumberFormat moneyFmt;
  final double barHeight;
  final Color medalColor;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: highlight ? 20 : 16,
            backgroundColor: AppColors.secondary.withValues(alpha: 0.12),
            child: Text(
              entry.name.isNotEmpty ? entry.name[0].toUpperCase() : '?',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.secondary,
                fontSize: highlight ? 15 : 12,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            entry.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: scheme.onSurface,
            ),
          ),
          Text(
            moneyFmt.format(entry.amount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              height: 1.2,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            height: barHeight,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: highlight
                  ? const Color(0xFF004AC6).withValues(alpha: 0.18)
                  : AppColors.secondary.withValues(alpha: 0.08),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(10)),
              border: Border(top: BorderSide(color: medalColor, width: 3)),
            ),
            alignment: Alignment.topCenter,
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              '#${entry.rank}',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: medalColor,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
