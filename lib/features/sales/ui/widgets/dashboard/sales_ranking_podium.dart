import 'package:giroz_erp/features/sales/ui/widgets/dashboard/sales_ranking_podium_column.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/sales_ranking_entry.dart';
import 'package:flutter/material.dart';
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

