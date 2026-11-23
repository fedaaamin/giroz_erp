import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_pipeline_stageLookup.dart';
import 'package:giroz_erp/features/crm/ui/widgets/board/kanban_card/lead_kanban_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmLeadsListPane extends StatelessWidget {
  const CrmLeadsListPane({
    super.key,
    required this.loading,
    required this.errorMessage,
    required this.leadsEmpty,
    required this.leadGroups,
    required this.stageById,
    required this.scrollController,
    required this.onRetry,
    required this.customerKeyForCard,
    required this.lifetimeTotalFor,
    required this.closedLeadCountFor,
    required this.countClosedCustomerLeads,
    required this.onOpenLead,
    required this.onEditLead,
    required this.onDeleteLead,
    required this.canEditOrDelete,
    required this.isStageOverdue,
    required this.onDragStarted,
    required this.onDragUpdate,
    required this.onDragEnded,
  });

  final bool loading;
  final String? errorMessage;
  final bool leadsEmpty;
  final List<List<LeadCard>> leadGroups;
  final Map<String, CrmPipelineStageLookUp> stageById;
  final ScrollController scrollController;
  final VoidCallback onRetry;
  final String Function(LeadCard card) customerKeyForCard;
  final double? Function(LeadCard card) lifetimeTotalFor;
  final int Function(LeadCard card) closedLeadCountFor;
  final bool countClosedCustomerLeads;
  final void Function(LeadCard card) onOpenLead;
  final void Function(LeadCard card)? onEditLead;
  final void Function(LeadCard card)? onDeleteLead;
  final bool Function(LeadCard card) canEditOrDelete;
  final bool Function(LeadCard card) isStageOverdue;
  final void Function(LeadCard card) onDragStarted;
  final void Function(Offset global) onDragUpdate;
  final VoidCallback onDragEnded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    if (loading && leadsEmpty) {
      return ListView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
      );
    }
    if (errorMessage != null && leadsEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(errorMessage!),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
          ],
        ),
      );
    }
    if (leadGroups.isEmpty) {
      return Center(
        child: Text(
          l10n.noResults,
          style: TextStyle(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return ListView.separated(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 88),
      itemCount: leadGroups.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final group = leadGroups[index];
        final representative = group.first;
        final column = stageById[representative.statusId];
        final stage = column?.stage ?? LeadStage.lead;
        final stageLabel = column?.title.isNotEmpty == true
            ? column!.title
            : stage.badgeLabel;
        final mergedCount = group.length;
        final summedValue = group.fold<double>(
          0,
          (sum, item) => sum + item.targetAmount,
        );
        final amountOverride = mergedCount > 1 ? summedValue : null;
        final customerKey = customerKeyForCard(representative);
        final loadedTotal = stage.isTerminal
            ? lifetimeTotalFor(representative)
            : 0.0;
        final lifetimeLoading = stage.isTerminal && loadedTotal == null;
        final customerLeadCount = _leadCountForCard(
          stage,
          mergedCount,
          countClosedCustomerLeads,
          () => closedLeadCountFor(representative),
        );
        return KeyedSubtree(
          key: ValueKey(
            mergedCount > 1 ? 'customer-$customerKey' : representative.id,
          ),
          child: LeadKanbanCard(
            card: representative,
            stage: stage,
            stageLabel: stageLabel,
            amountOverride: amountOverride,
            hideQuotation: mergedCount > 1,
            mergedLeadCount: mergedCount,
            customerLifetimeTotal: loadedTotal ?? 0,
            lifetimeLoading: lifetimeLoading,
            customerLeadCount: customerLeadCount,
            isOverdue: isStageOverdue(representative),
            onTap: () => onOpenLead(representative),
            onEdit: canEditOrDelete(representative) && onEditLead != null
                ? () => onEditLead!(representative)
                : null,
            onDelete: canEditOrDelete(representative) && onDeleteLead != null
                ? () => onDeleteLead!(representative)
                : null,
            onDragStarted: () => onDragStarted(representative),
            onDragUpdate: onDragUpdate,
            onDragEnded: onDragEnded,
          ),
        );
      },
    );
  }
}

int _leadCountForCard(
  LeadStage stage,
  int mergedCount,
  bool countClosedCustomerLeads,
  int Function() closedLeadCountFor,
) {
  if (!stage.isTerminal) return 0;
  if (!countClosedCustomerLeads) return mergedCount;
  return closedLeadCountFor();
}
