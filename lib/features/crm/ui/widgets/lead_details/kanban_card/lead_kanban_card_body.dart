import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/kanban_card/lead_kanban_card_actions.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/kanban_card/lead_kanban_card_header.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/kanban_card/lead_kanban_card_lifetime.dart';
import 'package:intl/intl.dart';

class LeadKanbanCardBody extends StatelessWidget {
  const LeadKanbanCardBody({
    super.key,
    required this.card,
    required this.stage,
    required this.stageLabel,
    this.amountOverride,
    this.hideQuotation = false,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.customerLifetimeTotal = 0,
    this.lifetimeLoading = false,
    this.customerLeadCount = 0,
    this.mergedLeadCount = 1,
    this.isOverdue = false,
  });

  final LeadCard card;
  final LeadStage stage;
  final String stageLabel;
  final double? amountOverride;
  final bool hideQuotation;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final double customerLifetimeTotal;
  final bool lifetimeLoading;
  final int customerLeadCount;
  final int mergedLeadCount;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final amount = amountOverride ?? card.targetAmount;
    final valueLabel = NumberFormat('#,##0.00', 'en').format(amount);
    final showActions = onEdit != null || onDelete != null;
    final showCustomerLifetime = stage.isTerminal;
    final fillColor = isOverdue
        ? AppColors.danger.withValues(alpha: isDark ? 0.22 : 0.12)
        : (isDark ? scheme.surfaceContainerLow : Colors.white);
    final borderColor = isOverdue
        ? AppColors.danger
        : scheme.outlineVariant.withValues(alpha: 0.45);
    final stripeColor =
        isOverdue ? AppColors.danger.withValues(alpha: 0.50) : AppColors.secondary;

    return Material(
      color: fillColor,
      elevation: 0,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(width: 4, color: stripeColor),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LeadKanbanCardHeader(
                      card: card,
                      stageLabel: stageLabel,
                      isTerminal: stage.isTerminal,
                      mergedLeadCount: mergedLeadCount,
                      hideQuotation: hideQuotation,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            card.assignedUserName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: scheme.onSurfaceVariant,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Flexible(
                          child: Text(
                            card.source,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              color: scheme.onSurfaceVariant,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$valueLabel EGP',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    if (showCustomerLifetime) ...[
                      const SizedBox(height: 10),
                      LeadKanbanCardLifetimeBanner(
                        customerLifetimeTotal: customerLifetimeTotal,
                        customerLeadCount: customerLeadCount,
                        isWin: stage == LeadStage.closedWon,
                        loading: lifetimeLoading,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: List.generate(5, (i) {
                        final filled = i < card.rating.clamp(0, 5);
                        return Icon(
                          filled
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 18,
                          color: filled
                              ? AppColors.secondary
                              : scheme.outlineVariant,
                        );
                      }),
                    ),
                    if (showActions) ...[
                      const SizedBox(height: 10),
                      LeadKanbanCardActions(onEdit: onEdit, onDelete: onDelete),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
