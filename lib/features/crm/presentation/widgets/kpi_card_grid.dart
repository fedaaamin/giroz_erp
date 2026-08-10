import 'package:flutter/material.dart';
import 'package:giroz_erp/core/presentation/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class KpiCardGrid extends StatelessWidget {
  const KpiCardGrid({super.key, required this.kpis});

  final List<CrmKpiMetric> kpis;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: kpis.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.25,
      ),
      itemBuilder: (context, index) => CrmKpiCard(metric: kpis[index]),
    );
  }
}

class CrmKpiCard extends StatelessWidget {
  const CrmKpiCard({super.key, required this.metric});

  final CrmKpiMetric metric;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final style = _styleFor(metric.id);

    final title = switch (metric.id) {
      'targeted' => l10n.crmKpiTargeted,
      'closed' => l10n.crmKpiClosed,
      'pipeline' => l10n.crmKpiPipeline,
      'rate' => l10n.crmKpiRate,
      _ => metric.id,
    };

    final trendLabel = metric.trend == CrmTrendDirection.stable
        ? l10n.crmTrendStable
        : metric.trendLabel;

    final trendColor = switch (metric.trend) {
      CrmTrendDirection.up => const Color(0xFF16A34A),
      CrmTrendDirection.down => const Color(0xFFEF4444),
      CrmTrendDirection.stable => scheme.onSurfaceVariant,
    };

    final trendIcon = switch (metric.trend) {
      CrmTrendDirection.up => Icons.trending_up,
      CrmTrendDirection.down => Icons.trending_down,
      CrmTrendDirection.stable => Icons.horizontal_rule,
    };
    final favoriteType = DashboardWidgetType.fromCrmKpiId(metric.id);

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? scheme.surfaceContainerHigh.withValues(alpha: 0.7)
            : Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? scheme.outlineVariant.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1F2687).withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(width: 4, color: style.borderColor),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.1,
                          letterSpacing: 0.66,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Icon(style.icon, size: 16, color: style.borderColor),
                    if (favoriteType != null)
                      WidgetFavoriteButton(type: favoriteType, size: 16),
                  ],
                ),
                const Spacer(),
                Text(
                  metric.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    color: isDark ? scheme.onSurface : AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(trendIcon, size: 12, color: trendColor),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        trendLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                          color: trendColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static ({Color borderColor, IconData icon}) _styleFor(String id) {
    return switch (id) {
      'targeted' => (
          borderColor: const Color(0xFF2170E4),
          icon: Icons.track_changes,
        ),
      'closed' => (
          borderColor: AppColors.accentGreen,
          icon: Icons.check_circle,
        ),
      'pipeline' => (
          borderColor: AppColors.secondary,
          icon: Icons.storage,
        ),
      'rate' => (
          borderColor: const Color(0xFFBA1A1A),
          icon: Icons.analytics,
        ),
      _ => (borderColor: AppColors.secondary, icon: Icons.insights),
    };
  }
}
