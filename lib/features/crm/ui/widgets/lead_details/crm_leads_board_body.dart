import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/claims/crm_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_customer_key.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_pipeline_stageLookup.dart';
import 'package:giroz_erp/features/crm/logic/crm_lead_helpers.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_cubit.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_state.dart';
import 'package:giroz_erp/features/crm/ui/widgets/add_lead/crm_add_lead_fab.dart';
import 'package:giroz_erp/features/crm/ui/widgets/desgin/crm_module_app_bar.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/crm_leads_list_pane.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/timeline/crm_leads_stage_summary_card.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/crm_leads_stage_toolbar.dart';
import 'package:giroz_erp/features/crm/ui/widgets/stage/crm_stage_rail.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class CrmLeadsBoardBody extends StatelessWidget {
  const CrmLeadsBoardBody({
    super.key,
    required this.stageRailKey,
    required this.leadsScrollController,
    required this.onHome,
    required this.onAdvancedSearch,
    required this.onAddLead,
    required this.onOpenLead,
    required this.onEditLead,
    this.onDeleteLead,
    required this.onAcceptDrop,
  });

  final GlobalKey<CrmStageRailState> stageRailKey;
  final ScrollController leadsScrollController;
  final VoidCallback? onHome;
  final VoidCallback onAdvancedSearch;
  final VoidCallback onAddLead;
  final ValueChanged<LeadCard> onOpenLead;
  final ValueChanged<LeadCard> onEditLead;
  final ValueChanged<LeadCard>? onDeleteLead;
  final Future<void> Function(LeadCard lead, CrmPipelineStageLookUp target)
  onAcceptDrop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<ClaimsCubit, ClaimsState>(
      buildWhen: (prev, next) =>
          prev.claimCodes != next.claimCodes || prev.status != next.status,
      builder: (context, claims) {
        return BlocBuilder<CrmCubit, CrmState>(
          builder: (context, state) {
            final cubit = context.read<CrmCubit>();
            final stageById = state.stageById;
            final leads = CrmClaimAccess.filterLeadsByAssigneeClaim(
              claims,
              state.visibleLeads,
            );
            final selectedStage = state.selectedBoardStage;
            final mergeByCustomer = selectedStage?.stage.isTerminal ?? false;
            final leadGroups = mergeByCustomer
                ? LeadCustomerKey.groupCardsByCustomer(leads)
                : leads.map((lead) => [lead]).toList(growable: false);
            final stageLeadsCount = selectedStage == null ? 0 : leads.length;
            final stageCardCount = selectedStage == null
                ? 0
                : leadGroups.length;
            final totalAmount = selectedStage == null
                ? 0.0
                : _stageTotal(leads, selectedStage.id);
            final amountFmt = NumberFormat.currency(
              locale: 'en_US',
              symbol: '',
              decimalDigits: 0,
            );
            final formattedAmount =
                '${amountFmt.format(totalAmount).trim()} EGP';
            return Scaffold(
              backgroundColor: Colors.transparent,
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.endFloat,
              floatingActionButton: CrmAddLeadFab(onPressed: onAddLead),
              appBar: CrmModuleAppBar(
                onHome: onHome,
                actions: [
                  IconButton(
                    tooltip: l10n.crmAdvancedSearch,
                    onPressed: onAdvancedSearch,
                    icon: Badge(
                      isLabelVisible: state.advancedFilters.isActive,
                      smallSize: 8,
                      backgroundColor: AppColors.secondaryBright,
                      child: Icon(
                        Icons.search_rounded,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              body: AppPullRefresh(
                onRefresh: () => context.read<CrmCubit>().loadLeads(),
                refreshing: state.leadsLoading,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            CrmLeadsStageToolbar(
                              stageTitle: selectedStage?.title,
                              onClearStage: () =>
                                  context.read<CrmCubit>().clearStageFilter(),
                            ),
                            if (selectedStage != null)
                              CrmLeadsStageSummaryCard(
                                title: selectedStage.title,
                                mergeByCustomer: mergeByCustomer,
                                stageCardCount: stageCardCount,
                                stageLeadsCount: stageLeadsCount,
                                formattedAmount: formattedAmount,
                              ),
                            Expanded(
                              child: CrmLeadsListPane(
                                loading: state.leadsLoading,
                                errorMessage: state.errorMessage,
                                leadsEmpty: state.leads.isEmpty,
                                leadGroups: leadGroups,
                                stageById: stageById,
                                scrollController: leadsScrollController,
                                onRetry: () =>
                                    context.read<CrmCubit>().loadLeads(),
                                customerKeyForCard: cubit.customerKeyForCard,
                                lifetimeTotalFor: (card) =>
                                    LeadCustomerKey.totalForClosedCards(
                                      state.leads,
                                      LeadCustomerKey.cardClosedAmountId(card),
                                      stageById,
                                    ),
                                closedLeadCountFor: (card) =>
                                    LeadCustomerKey.closedCardCount(
                                      state.leads,
                                      LeadCustomerKey.cardClosedAmountId(card),
                                      stageById,
                                    ),
                                countClosedCustomerLeads: selectedStage == null,
                                onOpenLead: onOpenLead,
                                onEditLead: onEditLead,
                                onDeleteLead: onDeleteLead,
                                canEditOrDelete: (card) {
                                  final claims = context
                                      .read<ClaimsCubit>()
                                      .state;
                                  final stage = stageById[card.statusId]
                                          ?.stage ??
                                      LeadStage.lead;
                                  return CrmClaimAccess.canEditLeadCard(
                                        claims,
                                        card,
                                        stage: stage,
                                      ) &&
                                      cubit.canEditOrDelete(card);
                                },
                                isStageOverdue: (card) {
                                  final column = stageById[card.statusId];
                                  if (column == null) return false;
                                  return isCardStageOverdue(
                                    card: card,
                                    stage: column,
                                  );
                                },
                                onDragStarted: (card) =>
                                    context.read<CrmCubit>().startDrag(card),
                                onDragUpdate: (global) => stageRailKey
                                    .currentState
                                    ?.handleDragPointer(global),
                                onDragEnded: () {
                                  stageRailKey.currentState?.stopAutoScroll();
                                  context.read<CrmCubit>().endDrag();
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      CrmStageRail(
                        key: stageRailKey,
                        state: state,
                        onSelect: (column) =>
                            context.read<CrmCubit>().setStageFilter(column.id),
                        onAccept: onAcceptDrop,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

double _stageTotal(List<LeadCard> leads, String statusId) {
  var total = 0.0;
  for (final lead in leads) {
    if (lead.statusId == statusId) total += lead.targetAmount;
  }
  return total;
}
