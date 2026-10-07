import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadKanbanCardHeader extends StatelessWidget {
  const LeadKanbanCardHeader({
    super.key,
    required this.lead,
    required this.mergedLeadCount,
  });

  final Lead lead;
  final int mergedLeadCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final title = lead.name.trim().isNotEmpty
        ? lead.name.trim()
        : lead.displayCustomerName;
    final customerName = lead.customerName.trim().isNotEmpty
        ? lead.customerName.trim()
        : lead.company.trim();
    final showCustomer = customerName.isNotEmpty && customerName != title;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ),
              ),
              if (showCustomer) ...[
                const SizedBox(height: 2),
                Text(
                  customerName,

                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (mergedLeadCount > 1) ...[
                const SizedBox(height: 2),
                Text(
                  l10n.crmMergedLeadsCount(mergedLeadCount),
                  style: const TextStyle(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ] else if (lead.quotationNumber != null) ...[
                const SizedBox(height: 2),
                Text(
                  lead.quotationNumber!,
                  style: const TextStyle(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  lead.displayStageLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.secondary,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
        ),
        CircleAvatar(
          radius: 16,
          backgroundColor: AppColors.secondaryBright,
          child: Text(
            lead.ownerInitial,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}
