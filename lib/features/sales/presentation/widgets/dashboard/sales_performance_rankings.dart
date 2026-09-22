import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_dashboard.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_profile_details_args.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/sales_analytics_state.dart';
import 'package:giroz_erp/features/sales/presentation/pages/sales_profile_details_page.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/dashboard/sales_ranking_list_tile.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/dashboard/sales_ranking_mode_toggle.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/dashboard/sales_ranking_podium.dart';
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
          SalesRankingModeToggle(
            mode: mode,
            onChanged: onModeChanged,
            customersLabel: l10n.customers,
            teamsLabel: l10n.salesTeams,
          ),
          const SizedBox(height: 20),
          if (podium.length >= 3)
            SalesRankingPodium(
              entries: podium,
              moneyFmt: _money,
              onTap: (entry) => _openDetails(context, entry),
            )
          else
            ...podium.map(
              (e) => SalesRankingListTile(
                entry: e,
                moneyFmt: _money,
                onTap: () => _openDetails(context, e),
              ),
            ),
          const SizedBox(height: 8),
          for (final entry in list)
            SalesRankingListTile(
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
