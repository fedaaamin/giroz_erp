import 'package:flutter/material.dart';
import 'package:giroz_erp/core/presentation/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CampaignPerformance extends StatefulWidget {
  const CampaignPerformance({super.key, required this.campaigns});

  final List<CrmCampaign> campaigns;

  @override
  State<CampaignPerformance> createState() => _CampaignPerformanceState();
}

class _CampaignPerformanceState extends State<CampaignPerformance> {
  bool _barChartMode = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark
            ? scheme.surfaceContainerHigh.withValues(alpha: 0.7)
            : Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? scheme.outlineVariant.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1F2687).withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.crmCampaignPerformance,
                      style: TextStyle(
                        fontSize: 18,
                        height: 24 / 18,
                        fontWeight: FontWeight.w800,
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
                      ),
                    ),
                    if (_barChartMode) ...[
                      const SizedBox(height: 2),
                      Text(
                        l10n.crmCampaignBreakdown,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const WidgetFavoriteButton(
                type: DashboardWidgetType.campaignPerformance,
              ),
              IconButton(
                tooltip: _barChartMode
                    ? l10n.crmCampaignPerformance
                    : l10n.crmCampaignBreakdown,
                onPressed: () => setState(() => _barChartMode = !_barChartMode),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(width: 32, height: 32),
                style: IconButton.styleFrom(
                  minimumSize: const Size(32, 32),
                  maximumSize: const Size(32, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: _barChartMode
                      ? AppColors.secondary
                      : scheme.onSurfaceVariant,
                ),
                icon: Icon(
                  _barChartMode ? Icons.view_list_rounded : Icons.equalizer,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: _barChartMode
                ? _CampaignBarChart(
                    key: const ValueKey('bar'),
                    campaigns: widget.campaigns,
                  )
                : _CampaignProgressList(
                    key: const ValueKey('list'),
                    campaigns: widget.campaigns,
                  ),
          ),
        ],
      ),
    );
  }
}

class _CampaignProgressList extends StatelessWidget {
  const _CampaignProgressList({super.key, required this.campaigns});

  final List<CrmCampaign> campaigns;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: campaigns.map((campaign) {
        final label = _campaignLabel(l10n, campaign.id);
        return Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    '${campaign.percent.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(campaign.labelColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  height: 10,
                  child: Stack(
                    children: [
                      Container(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.black.withValues(alpha: 0.05),
                      ),
                      FractionallySizedBox(
                        widthFactor: (campaign.percent / 100).clamp(0, 1),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: LinearGradient(
                              colors: [
                                Color(campaign.startColor),
                                Color(campaign.endColor),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _CampaignBarChart extends StatelessWidget {
  const _CampaignBarChart({super.key, required this.campaigns});

  final List<CrmCampaign> campaigns;

  static const _fallbackColors = <Color>[
    Color(0xFFD32F2F),
    Color(0xFF1A2B3C),
    Color(0xFF5F9EA0),
    Color(0xFF0056D2),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final labels = campaigns.map((c) => _shortLabel(l10n, c.id)).toList();
    final values = campaigns.map((c) => c.percent).toList();
    final colors = List<Color>.generate(campaigns.length, (i) {
      return Color(campaigns[i].startColor);
    });

    // Match screenshot palette if campaign colors are too similar.
    for (var i = 0; i < colors.length; i++) {
      if (i < _fallbackColors.length && campaigns[i].startColor == 0) {
        colors[i] = _fallbackColors[i];
      }
    }

    return SizedBox(
      height: 220,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 36,
            child: Column(
              children: [
                for (final tick in const ['100', '75', '50', '25', '0'])
                  Expanded(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Text(
                        tick,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: CustomPaint(
                    painter: _DepartmentStyleBarPainter(
                      values: values,
                      colors: colors.isEmpty ? _fallbackColors : colors,
                      gridColor: scheme.outlineVariant.withValues(alpha: 0.45),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final label in labels)
                      Expanded(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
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
}

class _DepartmentStyleBarPainter extends CustomPainter {
  _DepartmentStyleBarPainter({
    required this.values,
    required this.colors,
    required this.gridColor,
  });

  final List<double> values;
  final List<Color> colors;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    // 5 horizontal grid lines (0..100)
    for (var i = 0; i < 5; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    const maxV = 100.0;
    final count = values.length;
    final slot = size.width / count;
    final barWidth = slot * 0.42;

    for (var i = 0; i < count; i++) {
      final h = ((values[i] / maxV).clamp(0.0, 1.0)) * size.height;
      final x = slot * i + (slot - barWidth) / 2;
      final rect = Rect.fromLTWH(x, size.height - h, barWidth, h);
      canvas.drawRect(
        rect,
        Paint()..color = colors[i % colors.length],
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DepartmentStyleBarPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.colors != colors ||
        oldDelegate.gridColor != gridColor;
  }
}

String _campaignLabel(AppLocalizations l10n, String id) {
  return switch (id) {
    'instagram' => l10n.crmCampaignInstagram,
    'facebook' => l10n.crmCampaignFacebook,
    'outbound' => l10n.crmCampaignOutbound,
    _ => id,
  };
}

String _shortLabel(AppLocalizations l10n, String id) {
  return switch (id) {
    'instagram' => 'Instagram',
    'facebook' => 'Facebook',
    'outbound' => 'Outbound',
    _ => id,
  };
}
