import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/claims/crm_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/crm/ui/mixins/crm_leads_page_actions.dart';
import 'package:giroz_erp/features/crm/ui/mixins/crm_leads_stage_actions.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/crm_leads_board_body.dart';
import 'package:giroz_erp/features/crm/ui/widgets/stage/crm_stage_rail.dart';

/// CRM Kanban board with drag-and-drop stage transitions + business rules.
class CrmLeadsPage extends StatefulWidget {
  const CrmLeadsPage({super.key, this.onHome});

  final VoidCallback? onHome;

  @override
  State<CrmLeadsPage> createState() => _CrmLeadsPageState();
}

class _CrmLeadsPageState extends State<CrmLeadsPage>
    with CrmLeadsPageActions, CrmLeadsStageActions {
  final GlobalKey<CrmStageRailState> _stageRailKey =
      GlobalKey<CrmStageRailState>();
  final ScrollController _leadsScrollController = ScrollController();

  @override
  ScrollController get leadsScrollController => _leadsScrollController;

  @override
  void dispose() {
    _leadsScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClaimsCubit, ClaimsState>(
      buildWhen: (prev, next) =>
          prev.claimCodes != next.claimCodes || prev.status != next.status,
      builder: (context, claims) {
        return CrmLeadsBoardBody(
          stageRailKey: _stageRailKey,
          leadsScrollController: _leadsScrollController,
          onHome: widget.onHome,
          onAdvancedSearch: openAdvancedSearch,
          onAddLead: openAddLead,
          onOpenLead: openLeadDetails,
          onEditLead: openEditLead,
          onDeleteLead: CrmClaimAccess.canDeleteLead(claims)
              ? (card) {
                  deleteLeadCard(card);
                }
              : null,
          onAcceptDrop: handleStageDrop,
        );
      },
    );
  }
}
