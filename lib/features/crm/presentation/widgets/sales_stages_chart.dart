import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:giroz_erp/core/presentation/widgets/widget_favorite_button.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SalesStagesChart extends StatelessWidget {
  const SalesStagesChart({
    super.key,
    required this.successRatePercent,
    required this.stages,
  });

  final double successRatePercent;
  final List<CrmSalesStage> stages;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.crmSalesStages,
                  style: TextStyle(
                    fontSize: 18,
                    height: 24 / 18,
                    fontWeight: FontWeight.w700,
                    color: isDark ? scheme.onSurface : AppColors.onSurface,
                  ),
                ),
              ),
              const WidgetFavoriteButton(
                type: DashboardWidgetType.salesStagesRadial,
              ),
              // Icon(Icons.more_horiz, color: scheme.onSurfaceVariant, size: 20),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: SizedBox(
              width: 192,
              height: 192,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(192, 192),
                    painter: _MultiRingPainter(
                      stages: stages.take(3).toList(),
                      trackColor: isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.black.withValues(alpha: 0.03),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${successRatePercent.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 28,
                          height: 36 / 28,
                          letterSpacing: -0.84,
                          fontWeight: FontWeight.w800,
                          color: isDark ? scheme.onSurface : AppColors.onSurface,
                        ),
                      ),
                      Text(
                        l10n.crmSuccessRate.toUpperCase(),
                        style: TextStyle(
                          fontSize: 7,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: stages.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 16,
              childAspectRatio: 3.2,
            ),
            itemBuilder: (context, index) {
              final stage = stages[index];
              final label = switch (stage.id) {
                'closedWin' => l10n.crmStageClosedWin,
                'negotiation' => l10n.crmStageNegotiation,
                'lead' => l10n.crmStageLead,
                'qualify' => l10n.crmStageQualify,
                _ => stage.id,
              };
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.white.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: Color(stage.colorValue),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Text(
                      '${stage.percent.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MultiRingPainter extends CustomPainter {
  _MultiRingPainter({required this.stages, required this.trackColor});

  final List<CrmSalesStage> stages;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const stroke = 6.0;
    final radii = <double>[42, 34, 26];

    for (var i = 0; i < radii.length; i++) {
      final radius = radii[i] / 50 * (size.width / 2);
      final trackPaint = Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawCircle(center, radius, trackPaint);

      if (i >= stages.length) continue;
      final stage = stages[i];
      final progress = (stage.percent / 100).clamp(0.0, 1.0);
      final progressPaint = Paint()
        ..color = Color(stage.colorValue)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MultiRingPainter oldDelegate) {
    return oldDelegate.stages != stages || oldDelegate.trackColor != trackColor;
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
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
      child: child,
    );
  }
}
