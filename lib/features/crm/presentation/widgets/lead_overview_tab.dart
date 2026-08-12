import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details_info_widgets.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class LeadOverviewTab extends StatelessWidget {
  const LeadOverviewTab({
    super.key,
    required this.lead,
    required this.sameCustomerLeads,
    required this.onOpenLead,
    required this.showAllCustomerLeadDetails,
  });

  final Lead lead;
  final List<Lead> sameCustomerLeads;
  final ValueChanged<Lead> onOpenLead;
  final bool showAllCustomerLeadDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final phone = lead.phone.trim().isEmpty ? '+20 —' : lead.phone;
    final amountFmt = NumberFormat('#,##0.00', 'en');
    final totalValue = sameCustomerLeads.fold<double>(0, (s, e) => s + e.value);

    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        LeadInfoCard(
          title: l10n.crmCustomerDetails,
          children: [
            LeadInfoRow(
              icon: Icons.business_rounded,
              label: l10n.crmCompanyName,
              value: lead.company,
            ),
            const SizedBox(height: 14),
            LeadInfoRow(
              icon: Icons.mail_outline_rounded,
              label: l10n.crmEmailAddress,
              value: lead.email,
              valueColor: AppColors.secondary,
              underline: true,
            ),
            const SizedBox(height: 14),
            LeadInfoRow(
              icon: Icons.phone_iphone_rounded,
              label: l10n.crmPrimaryMobile,
              value: phone,
            ),
            const SizedBox(height: 14),
            LeadInfoRow(
              icon: Icons.location_on_outlined,
              label: l10n.crmBusinessAddress,
              value: l10n.crmDefaultAddress,
            ),
            const SizedBox(height: 14),
            LeadKeyValueRow(
              label: l10n.crmCustomerLeadsCount,
              value: '${sameCustomerLeads.length}',
            ),
            LeadKeyValueRow(
              label: l10n.crmCustomerPipelineValue,
              value: '${amountFmt.format(totalValue)} EGP',
            ),
          ],
        ),
        const SizedBox(height: 14),
        LeadInfoCard(
          title: l10n.crmThisLeadDetails,
          children: [
            LeadKeyValueRow(label: l10n.crmLeadName, value: lead.name),
            LeadKeyValueRow(
              label: l10n.crmLeadStatus,
              value: lead.stage.badgeLabel,
            ),
            LeadKeyValueRow(
              label: l10n.crmAmount,
              value: '${amountFmt.format(lead.value)} EGP',
            ),
            LeadKeyValueRow(
              label: l10n.crmAssignedSalesperson,
              value: lead.owner,
            ),
            LeadKeyValueRow(label: l10n.crmSource, value: lead.source),
            LeadKeyValueRow(
              label: l10n.crmQuotationNumber,
              value: lead.quotationNumber ?? '—',
            ),
            if (lead.lossReason != null)
              LeadKeyValueRow(
                label: l10n.crmClosedLostTitle,
                value: lead.lossReason!.label,
              ),
            if ((lead.feedbackNotes ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                l10n.crmFeedbackNotes,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                lead.feedbackNotes!.trim(),
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        LeadInfoCard(
          title: l10n.crmContactInformation,
          children: [
            LeadInfoRow(
              icon: Icons.mail_outline_rounded,
              label: l10n.crmEmailAddress,
              value: lead.email,
              valueColor: AppColors.secondary,
              underline: true,
            ),
            const SizedBox(height: 14),
            LeadInfoRow(
              icon: Icons.phone_iphone_rounded,
              label: l10n.crmPrimaryMobile,
              value: phone,
            ),
            const SizedBox(height: 14),
            LeadInfoRow(
              icon: Icons.person_outline_rounded,
              label: l10n.crmLeadName,
              value: lead.name,
            ),
          ],
        ),
        const SizedBox(height: 14),
        LeadInfoCard(
          title: l10n.crmProductInterest,
          children: [
            LeadKeyValueRow(
              label: l10n.crmPrimaryCategory,
              value: l10n.crmEnterpriseErp,
            ),
            LeadKeyValueRow(
              label: l10n.crmEstimatedUsers,
              value: l10n.crmDefaultSeats,
            ),
            LeadKeyValueRow(
              label: l10n.crmDecisionStage,
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.accentGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  l10n.crmDecisionReady.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.accentGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (showAllCustomerLeadDetails) ...[
          Text(
            l10n.crmAllCustomerLeadsDetails,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.crmAllCustomerLeadsDetailsHint,
            style: TextStyle(
              fontSize: 13,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          for (final item in sameCustomerLeads) ...[
            CustomerLeadDetailCard(
              lead: item,
              isCurrent: item.id == lead.id,
              onOpen: item.id == lead.id ? null : () => onOpenLead(item),
            ),
            const SizedBox(height: 12),
          ],
        ] else
          LeadInfoCard(
            title: l10n.crmSameCustomerLeads(sameCustomerLeads.length),
            children: [
              Text(
                l10n.crmSameCustomerLeadsClosedHint,
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              ...List.generate(sameCustomerLeads.length, (index) {
                final item = sameCustomerLeads[index];
                final isCurrent = item.id == lead.id;
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == sameCustomerLeads.length - 1 ? 0 : 10,
                  ),
                  child: Material(
                    color: isCurrent
                        ? AppColors.secondary.withValues(alpha: 0.06)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: isCurrent ? null : () => onOpenLead(item),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: const Color(0xFFDCE9FF),
                              child: Text(
                                item.initial,
                                style: const TextStyle(
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: isCurrent
                                          ? AppColors.secondary
                                          : scheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${item.stage.badgeLabel} • ${amountFmt.format(item.value)} EGP',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: scheme.onSurfaceVariant,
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
                            else
                              Icon(
                                Icons.chevron_right_rounded,
                                color: scheme.outline,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
      ],
    );
  }
}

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
        color: isDark ? scheme.surfaceContainerLow : scheme.surfaceContainerLowest,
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
