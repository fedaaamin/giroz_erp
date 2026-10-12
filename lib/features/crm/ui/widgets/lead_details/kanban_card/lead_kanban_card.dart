import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/kanban_card/lead_kanban_card_body.dart';

class LeadKanbanCard extends StatelessWidget {
  const LeadKanbanCard({
    super.key,
    required this.card,
    required this.stage,
    required this.stageLabel,
    required this.onTap,
    required this.onDragStarted,
    required this.onDragEnded,
    required this.onDragUpdate,
    this.amountOverride,
    this.hideQuotation = false,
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
  final VoidCallback onTap;
  final VoidCallback onDragStarted;
  final VoidCallback onDragEnded;
  final ValueChanged<Offset> onDragUpdate;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final double customerLifetimeTotal;
  final bool lifetimeLoading;
  final int customerLeadCount;
  final int mergedLeadCount;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    // Separate instances required — one Widget cannot be child + feedback
    // + childWhenDragging at the same time (content goes blank).
    if (stage.isTerminal) {
      return LeadKanbanCardBody(
        card: card,
        stage: stage,
        stageLabel: stageLabel,
        amountOverride: amountOverride,
        hideQuotation: hideQuotation,
        onTap: onTap,
        onEdit: onEdit,
        onDelete: onDelete,
        customerLifetimeTotal: customerLifetimeTotal,
        lifetimeLoading: lifetimeLoading,
        customerLeadCount: customerLeadCount,
        mergedLeadCount: mergedLeadCount,
        isOverdue: isOverdue,
      );
    }

    return LongPressDraggable<LeadCard>(
      data: card,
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
            child: LeadKanbanCardBody(
              card: card,
              stage: stage,
              stageLabel: stageLabel,
              amountOverride: amountOverride,
              hideQuotation: hideQuotation,
              isOverdue: isOverdue,
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.35,
        child: LeadKanbanCardBody(
          card: card,
          stage: stage,
          stageLabel: stageLabel,
          amountOverride: amountOverride,
          hideQuotation: hideQuotation,
          isOverdue: isOverdue,
        ),
      ),
      child: LeadKanbanCardBody(
        card: card,
        stage: stage,
        stageLabel: stageLabel,
        amountOverride: amountOverride,
        hideQuotation: hideQuotation,
        onTap: onTap,
        onEdit: onEdit,
        onDelete: onDelete,
        isOverdue: isOverdue,
      ),
    );
  }
}
