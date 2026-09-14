import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/lead_kanban_card.dart';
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
    required this.onOpenLead,
    required this.onEditLead,
    required this.onDeleteLead,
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
  final double Function(String customerKey) lifetimeTotalFor;
  final void Function(Lead lead) onOpenLead;
  final void Function(Lead lead)? onEditLead;
  final void Function(Lead lead)? onDeleteLead;
  final void Function(Lead lead) onDragStarted;
  final void Function(Offset global) onDragUpdate;
  final VoidCallback onDragEnded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    if (loading && leadsEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (errorMessage != null && leadsEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(errorMessage!),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onRetry,
              child: Text(l10n.retry),
            ),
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
            ? representative.copyWith(
                value: summedValue,
                quotationNumber: null,
              )
            : representative;
        final customerKey = customerKeyForLead(representative);
        final lifetimeTotal = representative.stage.isTerminal
            ? lifetimeTotalFor(customerKey)
            : 0.0;
        final customerLeadCount =
            representative.stage.isTerminal ? mergedCount : 0;
        return KeyedSubtree(
          key: ValueKey(
            mergedCount > 1
                ? 'customer-$customerKey'
                : representative.id,
          ),
          child: LeadKanbanCard(
            lead: displayLead,
            mergedLeadCount: mergedCount,
            customerLifetimeTotal: lifetimeTotal,
            customerLeadCount: customerLeadCount,
            onTap: () => onOpenLead(representative),
            onEdit: representative.stage.canEditOrDelete && onEditLead != null
                ? () => onEditLead!(representative)
                : null,
            onDelete:
                representative.stage.canEditOrDelete && onDeleteLead != null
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
