import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmLeadsStageSummaryCard extends StatelessWidget {
  const CrmLeadsStageSummaryCard({
    super.key,
    required this.stage,
    required this.mergeByCustomer,
    required this.stageCardCount,
    required this.stageLeadsCount,
    required this.formattedAmount,
  });

  final LeadStage stage;
  final bool mergeByCustomer;
  final int stageCardCount;
  final int stageLeadsCount;
  final String formattedAmount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: AppColors.secondaryBright.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.secondaryBright.withValues(alpha: 0.35),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${stage.badgeLabel.toUpperCase()} Stage Summary',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.secondaryBright,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              mergeByCustomer
                  ? '$stageCardCount ${l10n.crmMergedCustomerCards} • $stageLeadsCount ${l10n.leads}'
                  : '$stageLeadsCount ${l10n.leads}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Total Amount: $formattedAmount',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
