import 'package:flutter/material.dart';
import 'package:giroz_erp/core/presentation/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_dashboard.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_profile_details_args.dart';
import 'package:giroz_erp/features/sales/presentation/dashboard/cubit/sales_analytics_state.dart';
import 'package:giroz_erp/features/sales/presentation/dashboard/pages/sales_profile_details_page.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class SalesPerformanceRankings extends StatelessWidget {
  const SalesPerformanceRankings({
    super.key,
    required this.entries,
    required this.mode,
    required this.expanded,
    required this.onModeChanged,
    required this.onShowMore,
    this.onEntryTap,
    this.showFavorite = true,
  });

  final List<SalesRankingEntry> entries;
  final SalesRankingMode mode;
  final bool expanded;
  final ValueChanged<SalesRankingMode> onModeChanged;
  final VoidCallback onShowMore;
  final ValueChanged<SalesRankingEntry>? onEntryTap;
  final bool showFavorite;

  void _openDetails(BuildContext context, SalesRankingEntry entry) {
    if (onEntryTap != null) {
      onEntryTap!(entry);
      return;
    }
    final kind = mode == SalesRankingMode.customers
        ? SalesProfileKind.customer
        : SalesProfileKind.salesTeam;
    openSalesProfileDetails(
      context,
      SalesProfileDetailsArgs(
        kind: kind,
        name: entry.name,
        amount: entry.amount,
        rank: entry.rank,
      ),
    );
  }

  static final _money = NumberFormat.compactCurrency(
    locale: 'en',
    symbol: '\$',
    decimalDigits: 1,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final podium = entries.where((e) => e.rank <= 3).toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));
    final listLimit = expanded ? entries.length : 7;
    final list = entries
        .where((e) => e.rank >= 4 && e.rank <= listLimit)
        .toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));
    final canShowMore = entries.any((e) => e.rank > 7);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? scheme.outlineVariant.withValues(alpha: 0.35)
              : AppColors.outlineVariant.withValues(alpha: 0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.performanceRankings,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: isDark ? scheme.onSurface : AppColors.onSurface,
                  ),
                ),
              ),
              if (showFavorite)
                const WidgetFavoriteButton(
                  type: DashboardWidgetType.salesPerformanceRankings,
                ),
            ],
          ),
          const SizedBox(height: 14),
          _ModeToggle(
            mode: mode,
            onChanged: onModeChanged,
            customersLabel: l10n.customers,
            teamsLabel: l10n.salesTeams,
          ),
          const SizedBox(height: 20),
          if (podium.length >= 3)
            _Podium(
              entries: podium,
              moneyFmt: _money,
              onTap: (entry) => _openDetails(context, entry),
            )
          else
            ...podium.map(
              (e) => _RankListTile(
                entry: e,
                moneyFmt: _money,
                onTap: () => _openDetails(context, e),
              ),
            ),
          const SizedBox(height: 8),
          for (final entry in list)
            _RankListTile(
              entry: entry,
              moneyFmt: _money,
              onTap: () => _openDetails(context, entry),
            ),
          if (canShowMore)
            Center(
              child: TextButton(
                onPressed: onShowMore,
                child: Text(expanded ? l10n.showLess : l10n.showMore),
              ),
            ),
        ],
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({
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
          _ToggleChip(
            label: customersLabel,
            selected: mode == SalesRankingMode.customers,
            onTap: () => onChanged(SalesRankingMode.customers),
          ),
          _ToggleChip(
            label: teamsLabel,
            selected: mode == SalesRankingMode.teams,
            onTap: () => onChanged(SalesRankingMode.teams),
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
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

class _Podium extends StatelessWidget {
  const _Podium({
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
            child: _PodiumColumn(
              entry: second,
              moneyFmt: moneyFmt,
              barHeight: 72,
              medalColor: const Color(0xFF9E9E9E),
              onTap: () => onTap(second),
            ),
          ),
          Expanded(
            child: _PodiumColumn(
              entry: first,
              moneyFmt: moneyFmt,
              barHeight: 100,
              medalColor: const Color(0xFFFFC107),
              highlight: true,
              onTap: () => onTap(first),
            ),
          ),
          Expanded(
            child: _PodiumColumn(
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

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({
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
            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
            border: Border(
              top: BorderSide(color: medalColor, width: 3),
            ),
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

class _RankListTile extends StatelessWidget {
  const _RankListTile({
    required this.entry,
    required this.moneyFmt,
    required this.onTap,
  });

  final SalesRankingEntry entry;
  final NumberFormat moneyFmt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '#${entry.rank}',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.secondary.withValues(alpha: 0.1),
            child: Text(
              entry.name.isNotEmpty ? entry.name[0].toUpperCase() : '?',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.secondary,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              entry.name,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
          ),
          Text(
            moneyFmt.format(entry.amount),
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.secondary,
            ),
          ),
        ],
        ),
      ),
    );
  }
}
