import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/kpi_record.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class KpiSummaryCard extends StatelessWidget {
  const KpiSummaryCard({
    super.key,
    required this.record,
    this.onTap,
  });

  final KpiRecord record;
  final VoidCallback? onTap;

  static final _dateFmt = DateFormat('d MMM yyyy');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final range =
        '${_dateFmt.format(record.startDate)} - ${_dateFmt.format(record.endDate)}';

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark
                ? scheme.surfaceContainerHigh.withValues(alpha: 0.8)
                : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.55),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: AppColors.secondary.withValues(alpha: 0.06),
                      border: Border.all(
                        color: AppColors.secondary.withValues(alpha: 0.1),
                      ),
                    ),
                    child: const Icon(
                      Icons.analytics_rounded,
                      color: AppColors.secondary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      range,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                        color: isDark ? scheme.onSurface : AppColors.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: KpiStatusBadge(status: record.status),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CustomPaint(
                painter: _DashedLinePainter(
                  color: scheme.outlineVariant.withValues(alpha: 0.7),
                ),
                child: const SizedBox(width: double.infinity, height: 1),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _MetricCol(
                      label: l10n.total.toUpperCase(),
                      value: _fmt(record.total),
                      scheme: scheme,
                      isDark: isDark,
                    ),
                  ),
                  Expanded(
                    child: _MetricCol(
                      label: l10n.employee.toUpperCase(),
                      value: _fmt(record.employeeScore),
                      scheme: scheme,
                      isDark: isDark,
                    ),
                  ),
                  Expanded(
                    child: _MetricCol(
                      label: l10n.manager.toUpperCase(),
                      value: _fmt(record.managerScore),
                      scheme: scheme,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _fmt(int? v) => v == null ? '—' : '$v';
}

class KpiStatusBadge extends StatelessWidget {
  const KpiStatusBadge({super.key, required this.status});

  final KpiStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (bg, fg, border, label) = switch (status) {
      KpiStatus.pendingManager => (
          const Color(0xFFFFFBEB),
          const Color(0xFFB45309),
          const Color(0xFFFEF3C7),
          l10n.pendingManager,
        ),
      KpiStatus.confirmed => (
          const Color(0xFFECFDF5),
          const Color(0xFF047857),
          const Color(0xFFD1FAE5),
          l10n.confirmed,
        ),
      KpiStatus.pendingEmployee => (
          const Color(0xFFF0F9FF),
          const Color(0xFF0369A1),
          const Color(0xFFE0F2FE),
          l10n.pendingEmployee,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: border),
      ),
      child: Text(
        label.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
          color: fg,
        ),
      ),
    );
  }
}

class _MetricCol extends StatelessWidget {
  const _MetricCol({
    required this.label,
    required this.value,
    required this.scheme,
    required this.isDark,
  });

  final String label;
  final String value;
  final ColorScheme scheme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10,
            letterSpacing: 0.6,
            fontWeight: FontWeight.w700,
            color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: isDark ? scheme.onSurface : AppColors.onSurface,
          ),
        ),
      ],
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const dash = 5.0;
    const gap = 4.0;
    var x = 0.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dash, 0), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
