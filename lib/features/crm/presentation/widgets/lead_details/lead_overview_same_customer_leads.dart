import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/customer_lead_detail_card.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/lead_details_info_widgets.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class LeadOverviewSameCustomerLeads extends StatelessWidget {
  const LeadOverviewSameCustomerLeads({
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
    final amountFmt = NumberFormat('#,##0.00', 'en');

    if (showAllCustomerLeadDetails) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
        ],
      );
    }

    return LeadInfoCard(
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
    );
  }
}
