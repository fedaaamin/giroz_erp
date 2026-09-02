import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class LeadKanbanCard extends StatelessWidget {
  const LeadKanbanCard({
    super.key,
    required this.lead,
    required this.onTap,
    required this.onDragStarted,
    required this.onDragEnded,
    required this.onDragUpdate,
    this.onEdit,
    this.onDelete,
    this.customerLifetimeTotal = 0,
    this.customerLeadCount = 0,
    this.mergedLeadCount = 1,
  });

  final Lead lead;
  final VoidCallback onTap;
  final VoidCallback onDragStarted;
  final VoidCallback onDragEnded;
  final ValueChanged<Offset> onDragUpdate;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final double customerLifetimeTotal;
  final int customerLeadCount;
  final int mergedLeadCount;

  @override
  Widget build(BuildContext context) {
    final lead = this.lead.localized(context);
    // Separate instances required — one Widget cannot be child + feedback
    // + childWhenDragging at the same time (content goes blank).
    if (lead.stage.isTerminal) {
      return _LeadCardBody(
        lead: lead,
        onTap: onTap,
        onEdit: onEdit,
        onDelete: onDelete,
        customerLifetimeTotal: customerLifetimeTotal,
        customerLeadCount: customerLeadCount,
        mergedLeadCount: mergedLeadCount,
      );
    }

    return LongPressDraggable<Lead>(
      data: this.lead,
      onDragStarted: onDragStarted,
      onDragUpdate: (details) => onDragUpdate(details.globalPosition),
      onDragEnd: (_) => onDragEnded(),
      feedback: Material(
        color: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 8,
        borderRadius: BorderRadius.circular(16),
        child: Opacity(
          opacity: 0.35,
          child: SizedBox(
            width: MediaQuery.sizeOf(context).width * 0.75,

            child: _LeadCardBody(
              lead: lead,
              customerLifetimeTotal: customerLifetimeTotal,
              customerLeadCount: customerLeadCount,
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.35,
        child: _LeadCardBody(
          lead: lead,
          customerLifetimeTotal: customerLifetimeTotal,
          customerLeadCount: customerLeadCount,
        ),
      ),
      child: _LeadCardBody(
        lead: lead,
        onTap: onTap,
        onEdit: onEdit,
        onDelete: onDelete,
        customerLifetimeTotal: customerLifetimeTotal,
        customerLeadCount: customerLeadCount,
      ),
    );
  }
}

class _LeadCardBody extends StatelessWidget {
  const _LeadCardBody({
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
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final valueLabel = NumberFormat('#,###', 'en').format(lead.value.round());
    final lifetimeLabel = NumberFormat.currency(
      locale: 'en_US',
      symbol: '',
      decimalDigits: 0,
    ).format(customerLifetimeTotal).trim();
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
            // Uniform border only — accent bar is a separate Positioned strip.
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
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lead.company,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: scheme.onSurface,
                                ),
                              ),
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
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  lead.stage.badgeLabel,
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
                            lead.initial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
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
                      Container(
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
                                  color: isWin
                                      ? Colors.green.shade800
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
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
                      Row(
                        children: [
                          if (onEdit != null)
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: onEdit,
                                icon: const Icon(Icons.edit_outlined, size: 16),
                                label: Text(l10n.edit),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.secondary,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                          if (onEdit != null && onDelete != null)
                            const SizedBox(width: 8),
                          if (onDelete != null)
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: onDelete,
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 16,
                                ),
                                label: Text(l10n.delete),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.danger,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                        ],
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
