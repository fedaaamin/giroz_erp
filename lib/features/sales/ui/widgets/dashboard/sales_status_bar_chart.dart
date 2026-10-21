import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/sales_dashboard.dart';
import 'package:giroz_erp/features/settings/data/models/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class SalesStatusBarChart extends StatelessWidget {
  const SalesStatusBarChart({
    super.key,
    required this.title,
    required this.bars,
    this.favoriteType,
    this.periodLabel,
    this.presetKey,
    this.fromDate,
    this.toDate,
    this.maxBarHeight = 120,
  });

  final String title;
  final List<SalesStatusBar> bars;
  final DashboardWidgetType? favoriteType;
  final String? periodLabel;
  final String? presetKey;
  final DateTime? fromDate;
  final DateTime? toDate;
  final double maxBarHeight;

  static final _money = NumberFormat('#,##0.00', 'en');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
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
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? scheme.onSurface : AppColors.onSurface,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _periodText(l10n),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.secondary,
                  ),
                ),
              ),
              if (favoriteType != null) ...[
                const SizedBox(width: 4),
                WidgetFavoriteButton(type: favoriteType!),
              ],
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: maxBarHeight + 48,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final bar in bars)
                  Expanded(
                    child: _BarColumn(
                      label: bar.label.isEmpty
                          ? _labelFor(l10n, bar.id)
                          : bar.label,
                      fraction: bar.fraction.clamp(0.0, 1.0),
                      totalValue: bar.totalValue,
                      color: Color(bar.colorValue),
                      maxHeight: maxBarHeight,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _periodText(AppLocalizations l10n) {
    final chosen = periodLabel?.trim() ?? '';
    if (chosen.isNotEmpty) return chosen;
    final fromKey = _labelForPreset(l10n, presetKey);
    if (fromKey.isNotEmpty) return fromKey;
    final range = _rangeText();
    if (range.isNotEmpty) return range;
    return l10n.all;
  }

  String _labelForPreset(AppLocalizations l10n, String? key) {
    return switch (key?.trim().toUpperCase()) {
      'TODAY' => l10n.today,
      'THIS_MONTH' => l10n.dateRangeThisMonth,
      'THIS_QUARTER' => l10n.dateRangeThisQuarter,
      'THIS_YEAR' => l10n.dateRangeThisYear,
      'LAST_MONTH' => l10n.dateRangeLastMonth,
      'LAST_YEAR' => l10n.dateRangeLastYear,
      null || '' => '',
      final other => other.replaceAll('_', ' '),
    };
  }

  String _rangeText() {
    final from = fromDate;
    final to = toDate;
    if (from == null && to == null) return '';
    final format = DateFormat('d MMM yyyy', 'en');
    if (from != null && to != null) {
      return '${format.format(from)} - ${format.format(to)}';
    }
    return format.format(from ?? to!);
  }

  static String _labelFor(AppLocalizations l10n, String id) {
    return switch (id) {
      'confirmed' => l10n.confirmed,
      'cancelled' => l10n.cancelled,
      'draft' => l10n.draft,
      'partially' => l10n.partially,
      'fully' => l10n.fully,
      _ => id,
    };
  }
}

class _BarColumn extends StatelessWidget {
  const _BarColumn({
    required this.label,
    required this.fraction,
    required this.totalValue,
    required this.color,
    required this.maxHeight,
  });

  final String label;
  final double fraction;
  final double totalValue;
  final Color color;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final height = (fraction * maxHeight).clamp(4.0, maxHeight);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              SalesStatusBarChart._money.format(totalValue),
              style: TextStyle(
                fontSize: 10,
                height: 1.1,
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 4),
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            width: double.infinity,
            height: height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              height: 1.1,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
