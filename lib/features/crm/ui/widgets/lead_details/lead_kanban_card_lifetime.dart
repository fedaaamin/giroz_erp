import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class LeadKanbanCardLifetimeBanner extends StatelessWidget {
  const LeadKanbanCardLifetimeBanner({
    super.key,
    required this.customerLifetimeTotal,
    required this.customerLeadCount,
    required this.isWin,
    this.loading = false,
  });

  final double customerLifetimeTotal;
  final int customerLeadCount;
  final bool isWin;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final lifetimeLabel = NumberFormat.currency(
      locale: 'en_US',
      symbol: '',
      decimalDigits: 0,
    ).format(customerLifetimeTotal).trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: isWin
            ? Colors.green.withValues(alpha: 0.09)
            : AppColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isWin
              ? Colors.green.withValues(alpha: 0.35)
              : AppColors.danger.withValues(alpha: 0.28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Customer Amount',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: isWin ? Colors.green.shade700 : AppColors.danger,
            ),
          ),
          const SizedBox(height: 4),
          if (loading)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: isWin ? Colors.green.shade700 : AppColors.danger,
              ),
            )
          else
            Text(
              '$lifetimeLabel EGP',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: isWin ? Colors.green.shade800 : AppColors.danger,
              ),
            ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              color: isWin
                  ? Colors.green.withValues(alpha: 0.15)
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              l10n.crmLeadsTotalCount(customerLeadCount),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: isWin ? Colors.green.shade800 : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
