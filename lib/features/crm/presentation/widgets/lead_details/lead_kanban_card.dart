import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/lead_kanban_card_body.dart';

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
      return LeadKanbanCardBody(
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
            child: LeadKanbanCardBody(
              lead: lead,
              customerLifetimeTotal: customerLifetimeTotal,
              customerLeadCount: customerLeadCount,
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.35,
        child: LeadKanbanCardBody(
          lead: lead,
          customerLifetimeTotal: customerLifetimeTotal,
          customerLeadCount: customerLeadCount,
        ),
      ),
      child: LeadKanbanCardBody(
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
