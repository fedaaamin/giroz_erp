import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details_item.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_move_comment.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_pipeline_stageLookup.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_card/lead_details_header.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_card/lead_details_pinned_tab_bar.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/notes/lead_files_tab.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/notes/lead_notes_tab.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_card/lead_overview_tab.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/timeline/lead_timeline_tab.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadDetailsBody extends StatelessWidget {
  const LeadDetailsBody({
    super.key,
    required this.item,
    required this.stageLabel,
    required this.quotationNumber,
    required this.isClosed,
    required this.tabs,
    required this.leadCode,
    required this.amount,
    required this.ownerInitials,
    required this.sameCustomerLeads,
    required this.customerClosedAmount,
    required this.stageById,
    required this.detailsLoading,
    required this.onCall,
    required this.onOpenLead,
    required this.onAddNote,
    required this.onEditComment,
    required this.onDeleteComment,
  });

  final LeadDetailsItem item;
  final String stageLabel;
  final String quotationNumber;
  final bool isClosed;
  final TabController tabs;
  final String leadCode;
  final String amount;
  final String ownerInitials;
  final List<LeadDetailsItem> sameCustomerLeads;
  final double customerClosedAmount;
  final Map<String, CrmPipelineStageLookUp> stageById;
  final bool detailsLoading;
  final VoidCallback onCall;
  final ValueChanged<LeadDetailsItem> onOpenLead;
  final VoidCallback onAddNote;
  final ValueChanged<LeadMoveComment> onEditComment;
  final ValueChanged<LeadMoveComment> onDeleteComment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tabBarBackground =
        isDark ? scheme.surface : const Color(0xFFF8F9FF);

    final tabBar = TabBar(
      controller: tabs,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      labelColor: AppColors.secondary,
      unselectedLabelColor: scheme.onSurfaceVariant,
      indicatorColor: AppColors.secondary,
      indicatorWeight: 2.5,
      labelStyle: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 14,
      ),
      unselectedLabelStyle: const TextStyle(
        fontWeight: FontWeight.w500,
        fontSize: 14,
      ),
      tabs: [
        Tab(text: l10n.crmTabOverview),
        Tab(text: l10n.crmTabTimeline),
        Tab(text: l10n.crmTabNotes),
        Tab(text: l10n.crmTabFiles),
      ],
    );

    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) {
        return [
          SliverToBoxAdapter(
            child: LeadDetailsHeader(
              item: item,
              stageLabel: stageLabel,
              quotationNumber: quotationNumber,
              leadCode: leadCode,
              amount: amount,
              ownerInitials: ownerInitials,
              onCall: onCall,
            ),
          ),
          LeadDetailsPinnedTabBar(
            tabBar: tabBar,
            backgroundColor: tabBarBackground,
          ),
        ];
      },
      body: detailsLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: tabs,
              children: [
                LeadOverviewTab(
                  item: item,
                  sameCustomerLeads: sameCustomerLeads,
                  isClosed: isClosed,
                  customerClosedAmount: customerClosedAmount,
                  stageById: stageById,
                  onOpenLead: onOpenLead,
                  showAllCustomerLeadDetails: isClosed,
                ),
                LeadTimelineTab(moves: item.moves),
                LeadNotesTab(
                  history: item.moves,
                  onAddNote: onAddNote,
                  onEditComment: onEditComment,
                  onDeleteComment: onDeleteComment,
                ),
                LeadFilesTab(moves: item.moves),
              ],
            ),
    );
  }
}
