import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_kanban_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmLeadsListPane extends StatelessWidget {
  const CrmLeadsListPane({
    super.key,
    required this.loading,
    required this.errorMessage,
    required this.leadsEmpty,
    required this.leadGroups,
    required this.scrollController,
    required this.onRetry,
    required this.customerKeyForLead,
    required this.lifetimeTotalFor,
    required this.closedLeadCountFor,
    required this.countClosedCustomerLeads,
    required this.onOpenLead,
    required this.onEditLead,
    required this.onDeleteLead,
    required this.canEditOrDelete,
    required this.onDragStarted,
    required this.onDragUpdate,
    required this.onDragEnded,
  });

  final bool loading;
  final String? errorMessage;
  final bool leadsEmpty;
  final List<List<Lead>> leadGroups;
  final ScrollController scrollController;
  final VoidCallback onRetry;
  final String Function(Lead lead) customerKeyForLead;
  final double? Function(Lead lead) lifetimeTotalFor;
  final int Function(Lead lead) closedLeadCountFor;
  final bool countClosedCustomerLeads;
  final void Function(Lead lead) onOpenLead;
  final void Function(Lead lead)? onEditLead;
  final void Function(Lead lead)? onDeleteLead;
  final bool Function(Lead lead) canEditOrDelete;
  final void Function(Lead lead) onDragStarted;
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
        final mergedCount = group.length;
        final summedValue = group.fold<double>(
          0,
          (sum, item) => sum + item.value,
        );
        final displayLead = mergedCount > 1
            ? representative.copyWith(value: summedValue, quotationNumber: null)
            : representative;
        final customerKey = customerKeyForLead(representative);
        final loadedTotal = representative.stage.isTerminal
            ? lifetimeTotalFor(representative)
            : 0.0;
        final lifetimeLoading =
            representative.stage.isTerminal && loadedTotal == null;
        final customerLeadCount = _leadCountForCard(
          representative,
          mergedCount,
          countClosedCustomerLeads,
          closedLeadCountFor,
        );
        return KeyedSubtree(
          key: ValueKey(
            mergedCount > 1 ? 'customer-$customerKey' : representative.id,
          ),
          child: LeadKanbanCard(
            lead: displayLead,
            mergedLeadCount: mergedCount,
            customerLifetimeTotal: loadedTotal ?? 0,
            lifetimeLoading: lifetimeLoading,
            customerLeadCount: customerLeadCount,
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
  Lead lead,
  int mergedCount,
  bool countClosedCustomerLeads,
  int Function(Lead lead) closedLeadCountFor,
) {
  if (!lead.stage.isTerminal) return 0;
  if (!countClosedCustomerLeads) return mergedCount;
  return closedLeadCountFor(lead);
}
