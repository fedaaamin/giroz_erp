import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/lead_kanban_card_actions.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/lead_kanban_card_header.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/lead_kanban_card_lifetime.dart';
import 'package:intl/intl.dart';

class LeadKanbanCardBody extends StatelessWidget {
  const LeadKanbanCardBody({
    super.key,
    required this.lead,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.customerLifetimeTotal = 0,
    this.customerLeadCount = 0,
    this.mergedLeadCount = 1,
  });

  final Lead lead;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final double customerLifetimeTotal;
  final int customerLeadCount;
  final int mergedLeadCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final valueLabel = NumberFormat('#,###', 'en').format(lead.value.round());
    final showActions =
        lead.stage.canEditOrDelete && (onEdit != null || onDelete != null);
    final showCustomerLifetime = lead.stage.isTerminal;
    final isWin = lead.stage == LeadStage.closedWon;

    return Material(
      color: isDark ? scheme.surfaceContainerLow : Colors.white,
      elevation: 0,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainerLow : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(width: 4, color: AppColors.secondary),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LeadKanbanCardHeader(
                      lead: lead,
                      mergedLeadCount: mergedLeadCount,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          lead.owner,
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          lead.source,
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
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
                        isWin: isWin,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: List.generate(3, (i) {
                        final filled = i < lead.rating.clamp(0, 3);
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
                      LeadKanbanCardActions(
                        onEdit: onEdit,
                        onDelete: onDelete,
                      ),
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
