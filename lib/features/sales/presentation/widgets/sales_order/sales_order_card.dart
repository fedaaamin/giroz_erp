import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/sales/domain/entities/sales_order.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/order_deliver_action.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class SalesOrderCard extends StatelessWidget {
  const SalesOrderCard({
    super.key,
    required this.order,
    this.onTap,
    this.onDeliver,
  });

  final SalesOrder order;
  final VoidCallback? onTap;
  final VoidCallback? onDeliver;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toString();
    final displayTotal =
        order.lineItems.isEmpty ? order.amount : order.grandTotal;
    final amount = NumberFormat('#,##0.00').format(displayTotal);
    final status = _statusStyle(order.status, isDark);
    const radius = 20.0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                      scheme.surfaceContainerHigh,
                      scheme.surface,
                    ]
                  : [
                      Colors.white,
                      const Color(0xFFF7FAFF),
                    ],
            ),
            border: Border.all(
              color: status.accent.withValues(alpha: isDark ? 0.35 : 0.18),
            ),
            boxShadow: [
              BoxShadow(
                color: status.accent.withValues(alpha: isDark ? 0.12 : 0.08),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 5,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          status.accent,
                          status.accent.withValues(alpha: 0.45),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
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
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.secondary
                                                .withValues(alpha: 0.1),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            '#${order.number}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 0.5,
                                              color: AppColors.secondary,
                                            ),
                                          ),
                                        ),
                                        if (order.salesRep != null) ...[
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              order.salesRep!,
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
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      order.customerName,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 17,
                                        height: 1.25,
                                        letterSpacing: -0.2,
                                        fontWeight: FontWeight.w800,
                                        color: isDark
                                            ? scheme.onSurface
                                            : AppColors.onSurface,
                                      ),
                                    ),
                                    if (order.quotationNumber != null) ...[
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.request_quote_outlined,
                                            size: 14,
                                            color: scheme.onSurfaceVariant,
                                          ),
                                          const SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              '${l10n.quotation} #${order.quotationNumber}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: scheme.onSurfaceVariant,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  _StatusPill(
                                    style: status,
                                    label: order.status,
                                  ),
                                  if (onDeliver != null) ...[
                                    const SizedBox(height: 8),
                                    OrderDeliverAction(
                                      compact: true,
                                      onPressed: onDeliver!,
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? scheme.surfaceContainerHighest
                                      .withValues(alpha: 0.45)
                                  : const Color(0xFFF1F5FB),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _MetaCell(
                                    icon: Icons.business_outlined,
                                    label: l10n.customerName,
                                    value: order.customerName,
                                  ),
                                ),
                                _MetaDivider(isDark: isDark),
                                Expanded(
                                  child: _MetaCell(
                                    icon: Icons.calendar_today_outlined,
                                    label: l10n.orderDate,
                                    value: AppDateFormatter.short(
                                      order.orderDate,
                                      locale: locale,
                                    ),
                                  ),
                                ),
                                _MetaDivider(isDark: isDark),
                                Expanded(
                                  child: _MetaCell(
                                    icon: Icons.payments_outlined,
                                    label: l10n.totalAmount,
                                    value: amount,
                                    trailing: order.currency,
                                    alignEnd: true,
                                    emphasize: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  _StatusStyle _statusStyle(String status, bool isDark) {
    return switch (status.toLowerCase()) {
      'confirmed' => _StatusStyle(
          accent: AppColors.accentGreen,
          bg: isDark
              ? AppColors.accentGreen.withValues(alpha: 0.18)
              : const Color(0xFFECFDF5),
          fg: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857),
          icon: Icons.check_circle_rounded,
        ),
      'processing' => _StatusStyle(
          accent: AppColors.secondary,
          bg: isDark
              ? AppColors.secondary.withValues(alpha: 0.2)
              : const Color(0xFFEFF6FF),
          fg: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8),
          icon: Icons.sync_rounded,
        ),
      'draft' => _StatusStyle(
          accent: const Color(0xFF64748B),
          bg: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xFFF1F5F9),
          fg: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
          icon: Icons.edit_note_rounded,
        ),
      _ => _StatusStyle(
          accent: AppColors.accentAmber,
          bg: isDark
              ? AppColors.accentAmber.withValues(alpha: 0.18)
              : const Color(0xFFFFFBEB),
          fg: isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
          icon: Icons.schedule_rounded,
        ),
    };
  }
}

class _StatusStyle {
  const _StatusStyle({
    required this.accent,
    required this.bg,
    required this.fg,
    required this.icon,
  });

  final Color accent;
  final Color bg;
  final Color fg;
  final IconData icon;
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.style, required this.label});

  final _StatusStyle style;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 14, color: style.fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: style.fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaDivider extends StatelessWidget {
  const _MetaDivider({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 36,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: isDark
          ? Colors.white.withValues(alpha: 0.08)
          : const Color(0xFFD5DEEA),
    );
  }
}

class _MetaCell extends StatelessWidget {
  const _MetaCell({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
    this.alignEnd = false,
    this.emphasize = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? trailing;
  final bool alignEnd;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cross =
        alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    return Column(
      crossAxisAlignment: cross,
      children: [
        Row(
          mainAxisAlignment:
              alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            Icon(icon, size: 12, color: scheme.outline),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9,
                  height: 1.2,
                  letterSpacing: 0.4,
                  fontWeight: FontWeight.w700,
                  color: scheme.outline,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (trailing == null)
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: alignEnd ? TextAlign.end : TextAlign.start,
            style: TextStyle(
              fontSize: emphasize ? 14 : 12,
              fontWeight: emphasize ? FontWeight.w800 : FontWeight.w700,
              color: scheme.onSurface,
            ),
          )
        else
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
                TextSpan(
                  text: ' $trailing',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: scheme.outline,
                  ),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
          ),
      ],
    );
  }
}
