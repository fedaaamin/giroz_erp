import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details_item.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../lead_value_row.dart';

class CustomerLeadDetailCard extends StatelessWidget {
  const CustomerLeadDetailCard({
    super.key,
    required this.item,
    required this.stageLabel,
    required this.stage,
    required this.isCurrent,
    this.onOpen,
  });

  final LeadDetailsItem item;
  final String stageLabel;
  final LeadStage stage;
  final bool isCurrent;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final amount =
        NumberFormat('#,##0.00', 'en').format(item.amountTargeted);
    final phone =
        item.customerPhone.trim().isEmpty ? '—' : item.customerPhone;
    final badge =
        stageLabel.trim().isEmpty ? stage.badgeLabel : stageLabel.trim();

    return Container(
      decoration: BoxDecoration(
        color:
            isDark ? scheme.surfaceContainerLow : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCurrent
              ? AppColors.secondary.withValues(alpha: 0.55)
              : scheme.outlineVariant.withValues(alpha: 0.75),
          width: isCurrent ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onOpen,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isCurrent
                    ? AppColors.secondary.withValues(alpha: 0.08)
                    : (isDark
                        ? scheme.surfaceContainerHigh.withValues(alpha: 0.35)
                        : const Color(0xFFEFF4FF)),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(14)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          badge,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: stage == LeadStage.closedWon
                                ? AppColors.accentGreen
                                : stage == LeadStage.closedLost
                                    ? scheme.error
                                    : AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isCurrent)
                    Text(
                      l10n.crmCurrentLead,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.secondary,
                      ),
                    )
                  else if (onOpen != null)
                    Icon(Icons.open_in_new_rounded, color: scheme.outline),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LeadKeyValueRow(label: l10n.crmPhoneNumber, value: phone),
                LeadKeyValueRow(
                  label: l10n.crmAssignedSalesperson,
                  value: item.assignedUserName,
                ),
                LeadKeyValueRow(label: l10n.crmSource, value: item.source),
                LeadKeyValueRow(
                  label: l10n.crmAmount,
                  value: '$amount EGP',
                ),
                if (stage == LeadStage.closedWon &&
                    item.salesOrders.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.crmSalesOrders,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final order in item.salesOrders)
                    LeadKeyValueRow(
                      label: order.number.isEmpty ? order.id : order.number,
                    ),
                ],
                if (item.moves.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.crmTabTimeline,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final move in item.moves.take(3))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '• ${move.movedBy}: ${move.from.badgeLabel} → ${move.to.badgeLabel}',
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
