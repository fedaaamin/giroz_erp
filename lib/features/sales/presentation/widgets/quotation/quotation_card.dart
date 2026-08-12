import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/core/utils/date_formatter.dart';
import 'package:giroz_erp/features/sales/domain/entities/quotation.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class QuotationCard extends StatelessWidget {
  const QuotationCard({
    super.key,
    required this.quotation,
    this.onTap,
  });

  final Quotation quotation;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toString();
    final money = NumberFormat('#,##0.00');
    final status = _statusStyle(quotation.status, isDark);
    final expiryExpired =
        quotation.status.toLowerCase() == 'expired' ||
            (quotation.expiryDate != null &&
                quotation.expiryDate!.isBefore(DateTime.now()) &&
                quotation.status.toLowerCase() != 'draft');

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
                                '#${quotation.number}',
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
                                boxShadow: [
                                  BoxShadow(
                                    color: status.fg.withValues(alpha: 0.12),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                              child: Text(
                                quotation.status.toUpperCase(),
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
                          quotation.customerName,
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        l10n.totalAmount.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: money.format(quotation.amount),
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? scheme.onSurface
                                    : AppColors.onSurface,
                              ),
                            ),
                            TextSpan(
                              text: ' ${quotation.currency}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
                      label: l10n.date,
                      value: AppDateFormatter.short(
                        quotation.createdAt,
                        locale: locale,
                      ),
                      muted: true,
                    ),
                  ),
                  Expanded(
                    child: _MetaCell(
                      label: l10n.expiry,
                      value: quotation.expiryDate == null
                          ? '—'
                          : AppDateFormatter.short(
                              quotation.expiryDate!,
                              locale: locale,
                            ),
                      emphasize: true,
                      danger: expiryExpired,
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
      'sent' => _StatusStyle(
          bg: isDark
              ? AppColors.secondary.withValues(alpha: 0.2)
              : const Color(0xFFD3E3FD).withValues(alpha: 0.35),
          fg: isDark ? const Color(0xFF93C5FD) : const Color(0xFF005A9C),
          border: AppColors.secondary.withValues(alpha: 0.25),
        ),
      'expired' => _StatusStyle(
          bg: isDark
              ? AppColors.danger.withValues(alpha: 0.18)
              : const Color(0xFFFFDAD6).withValues(alpha: 0.4),
          fg: isDark ? const Color(0xFFFCA5A5) : AppColors.danger,
          border: AppColors.danger.withValues(alpha: 0.25),
        ),
      _ => _StatusStyle(
          bg: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xFFE3E2E9),
          fg: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF44474E),
          border: const Color(0xFFC4C6D0).withValues(alpha: 0.4),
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
    this.muted = false,
    this.emphasize = false,
    this.danger = false,
  });

  final String label;
  final String value;
  final bool muted;
  final bool emphasize;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = danger
        ? AppColors.danger
        : (muted
            ? scheme.onSurfaceVariant
            : (emphasize ? scheme.onSurface : scheme.onSurfaceVariant));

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
            fontWeight: emphasize || danger ? FontWeight.w700 : FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}
