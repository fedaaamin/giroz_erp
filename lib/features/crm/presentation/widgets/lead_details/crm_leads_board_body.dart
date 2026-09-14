import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_customer_key.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_cubit.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_state.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/add_lead/crm_add_lead_fab.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/desgin/crm_module_app_bar.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/crm_leads_list_pane.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/crm_leads_stage_summary_card.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/crm_leads_stage_toolbar.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/stage/crm_stage_rail.dart';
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
    required this.onDeleteLead,
    required this.onAcceptDrop,
  });

  final GlobalKey<CrmStageRailState> stageRailKey;
  final ScrollController leadsScrollController;
  final VoidCallback? onHome;
  final VoidCallback onAdvancedSearch;
  final VoidCallback onAddLead;
  final ValueChanged<Lead> onOpenLead;
  final ValueChanged<Lead> onEditLead;
  final ValueChanged<Lead> onDeleteLead;
  final Future<void> Function(Lead lead, LeadStage target) onAcceptDrop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<CrmCubit, CrmState>(
      builder: (context, state) {
        final cubit = context.read<CrmCubit>();
        final leads = state.visibleLeads;
        final selectedStage = state.stageFilter;
        final mergeByCustomer = selectedStage?.isTerminal ?? false;
        final leadGroups = mergeByCustomer
            ? LeadCustomerKey.groupByCustomer(leads)
            : leads.map((lead) => [lead]).toList(growable: false);
        final stageLeadsCount = selectedStage == null ? 0 : leads.length;
        final stageCardCount =
            selectedStage == null ? 0 : leadGroups.length;
        final totalAmount = selectedStage == null
            ? 0.0
            : cubit.calculateTotalAmountForStage(selectedStage);
        final amountFmt = NumberFormat.currency(
          locale: 'en_US',
          symbol: '',
          decimalDigits: 0,
        );
        final formattedAmount = '${amountFmt.format(totalAmount).trim()} EGP';

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          floatingActionButton: CrmAddLeadFab(onPressed: onAddLead),
          appBar: CrmModuleAppBar(
            onHome: onHome,
            showAvatar: false,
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
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Column(
                  children: [
                    CrmLeadsStageToolbar(
                      stageFilter: state.stageFilter,
                      onClearStage: () =>
                          context.read<CrmCubit>().clearStageFilter(),
                    ),
                    if (selectedStage != null)
                      CrmLeadsStageSummaryCard(
                        stage: selectedStage,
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
                        scrollController: leadsScrollController,
                        onRetry: () => context.read<CrmCubit>().loadLeads(),
                        customerKeyForLead: cubit.customerKeyForLead,
                        lifetimeTotalFor:
                            cubit.calculateLifetimeTotalForCustomer,
                        onOpenLead: onOpenLead,
                        onEditLead: onEditLead,
                        onDeleteLead: onDeleteLead,
                        onDragStarted: (lead) =>
                            context.read<CrmCubit>().startDrag(lead),
                        onDragUpdate: (global) =>
                            stageRailKey.currentState?.handleDragPointer(
                          global,
                        ),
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
                onSelect: (stage) =>
                    context.read<CrmCubit>().setStageFilter(stage),
                onAccept: onAcceptDrop,
              ),
            ],
          ),
        );
      },
    );
  }
}
