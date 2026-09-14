import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/kpi_record.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class KpiDetailsHeroHeader extends StatelessWidget {
  const KpiDetailsHeroHeader({
    super.key,
    required this.title,
    required this.dateRange,
    required this.status,
  });

  final String title;
  final String dateRange;
  final KpiStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.02,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      dateRange,
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        KpiPendingBadge(status: status),
      ],
    );
  }
}

class KpiPendingBadge extends StatefulWidget {
  const KpiPendingBadge({super.key, required this.status});

  final KpiStatus status;

  @override
  State<KpiPendingBadge> createState() => _KpiPendingBadgeState();
}

class _KpiPendingBadgeState extends State<KpiPendingBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = switch (widget.status) {
      KpiStatus.pendingManager => l10n.pending,
      KpiStatus.pendingEmployee => l10n.pending,
      KpiStatus.confirmed => l10n.confirmed,
    };

    final (bg, fg, dot) = switch (widget.status) {
      KpiStatus.confirmed => (
          AppColors.accentGreen.withValues(alpha: 0.12),
          AppColors.accentGreen,
          AppColors.accentGreen,
        ),
      _ => (
          AppColors.accentAmber.withValues(alpha: 0.14),
          const Color(0xFF9A6B00),
          AppColors.accentAmber,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: widget.status == KpiStatus.confirmed
              ? AppColors.accentGreen.withValues(alpha: 0.28)
              : AppColors.accentAmber.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.status != KpiStatus.confirmed)
            AnimatedBuilder(
              animation: _pulse,
              builder: (context, child) {
                return Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dot.withValues(alpha: 0.5 + _pulse.value * 0.5),
                  ),
                );
              },
            )
          else
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(shape: BoxShape.circle, color: dot),
            ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.05,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
