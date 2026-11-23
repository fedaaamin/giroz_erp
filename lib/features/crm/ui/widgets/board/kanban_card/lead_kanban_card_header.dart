import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadKanbanCardHeader extends StatelessWidget {
  const LeadKanbanCardHeader({
    super.key,
    required this.card,
    required this.stageLabel,
    required this.isTerminal,
    required this.mergedLeadCount,
    this.hideQuotation = false,
  });

  final LeadCard card;
  final String stageLabel;
  final bool isTerminal;
  final int mergedLeadCount;
  final bool hideQuotation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final title = isTerminal
        ? card.displayCustomerName
        : (card.title.trim().isNotEmpty
              ? card.title.trim()
              : card.displayCustomerName);
    final customerName = card.customerName.trim();
    final showCustomer =
        !isTerminal && customerName.isNotEmpty && customerName != title;
    final quotation = card.quotationNumber.trim();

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
              ] else if (!hideQuotation && quotation.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  quotation,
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
                  stageLabel,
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
            card.ownerInitial,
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
