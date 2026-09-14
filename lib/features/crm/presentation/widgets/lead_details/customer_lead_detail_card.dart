import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/lead_details_info_widgets.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class CustomerLeadDetailCard extends StatelessWidget {
  const CustomerLeadDetailCard({
    super.key,
    required this.lead,
    required this.isCurrent,
    this.onOpen,
  });

  final Lead lead;
  final bool isCurrent;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final amount = NumberFormat('#,##0.00', 'en').format(lead.value);
    final phone = lead.phone.trim().isEmpty ? '—' : lead.phone;
    final notes = lead.feedbackNotes?.trim() ?? '';
    final dateFmt = DateFormat('dd MMM yyyy');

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
                          lead.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lead.stage.badgeLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: lead.stage == LeadStage.closedWon
                                ? AppColors.accentGreen
                                : lead.stage == LeadStage.closedLost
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
                LeadKeyValueRow(label: l10n.crmEmailAddress, value: lead.email),
                LeadKeyValueRow(label: l10n.crmPhoneNumber, value: phone),
                LeadKeyValueRow(
                  label: l10n.crmAssignedSalesperson,
                  value: lead.owner,
                ),
                LeadKeyValueRow(label: l10n.crmSource, value: lead.source),
                LeadKeyValueRow(
                  label: l10n.crmAmount,
                  value: '$amount EGP',
                ),
                LeadKeyValueRow(
                  label: l10n.crmQuotationNumber,
                  value: lead.quotationNumber ?? '—',
                ),
                LeadKeyValueRow(
                  label: l10n.crmCloseDate,
                  value: lead.closeDate == null
                      ? '—'
                      : dateFmt.format(lead.closeDate!),
                ),
                if (lead.lossReason != null)
                  LeadKeyValueRow(
                    label: l10n.crmClosedLostTitle,
                    value: lead.lossReason!.label,
                  ),
                if (lead.stageHistory.isNotEmpty) ...[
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
                  for (final h in lead.stageHistory.take(3))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '• ${h.movedBy}: ${h.from.badgeLabel} → ${h.to.badgeLabel}',
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
                if (notes.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.crmPrivateNotes,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notes,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      color: scheme.onSurfaceVariant,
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
