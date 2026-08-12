import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/sales/domain/entities/delivery.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class DeliveryCard extends StatelessWidget {
  const DeliveryCard({
    super.key,
    required this.delivery,
    this.onTap,
  });

  final Delivery delivery;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toString();
    final status = _statusStyle(delivery.status, isDark);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainerLow : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.35),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                '#${delivery.number}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                  color: AppColors.secondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: status.bg,
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(color: status.border),
                              ),
                              child: Text(
                                delivery.status.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                  color: status.fg,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          delivery.customerName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? scheme.onSurface
                                : AppColors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    Icons.local_shipping_rounded,
                    color: AppColors.secondary.withValues(alpha: 0.7),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Divider(
                height: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.25),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _MetaCell(
                      label: l10n.deliveryDate,
                      value: AppDateFormatter.short(
                        delivery.deliveryDate,
                        locale: locale,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _MetaCell(
                      label: l10n.orderNumber,
                      value: '#${delivery.orderNumber}',
                      emphasize: true,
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

  _StatusStyle _statusStyle(String status, bool isDark) {
    return switch (status.toLowerCase()) {
      'completed' => _StatusStyle(
          bg: isDark
              ? AppColors.accentGreen.withValues(alpha: 0.2)
              : const Color(0xFFE6F4EA),
          fg: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF1E7E34),
          border: AppColors.accentGreen.withValues(alpha: 0.25),
        ),
      'in progress' => _StatusStyle(
          bg: isDark
              ? AppColors.secondary.withValues(alpha: 0.2)
              : const Color(0xFFD3E3FD).withValues(alpha: 0.4),
          fg: isDark ? const Color(0xFF93C5FD) : AppColors.secondary,
          border: AppColors.secondary.withValues(alpha: 0.25),
        ),
      'cancelled' => _StatusStyle(
          bg: isDark
              ? AppColors.danger.withValues(alpha: 0.18)
              : const Color(0xFFFFDAD6).withValues(alpha: 0.4),
          fg: isDark ? const Color(0xFFFCA5A5) : AppColors.danger,
          border: AppColors.danger.withValues(alpha: 0.25),
        ),
      _ => _StatusStyle(
          bg: isDark
              ? AppColors.accentAmber.withValues(alpha: 0.2)
              : const Color(0xFFFFFBEB),
          fg: isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
          border: AppColors.accentAmber.withValues(alpha: 0.3),
        ),
    };
  }
}

class _StatusStyle {
  const _StatusStyle({
    required this.bg,
    required this.fg,
    required this.border,
  });

  final Color bg;
  final Color fg;
  final Color border;
}

class _MetaCell extends StatelessWidget {
  const _MetaCell({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
            color: emphasize ? scheme.onSurface : scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
