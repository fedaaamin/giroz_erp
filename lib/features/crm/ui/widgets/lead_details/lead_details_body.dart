import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_header.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_files_tab.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_notes_tab.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_overview_tab.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_timeline_tab.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class LeadDetailsBody extends StatelessWidget {
  const LeadDetailsBody({
    super.key,
    required this.lead,
    required this.tabs,
    required this.leadCode,
    required this.amount,
    required this.ownerInitials,
    required this.sameCustomerLeads,
    required this.onCall,
    required this.onOpenLead,
    required this.onAddNote,
  });

  final Lead lead;
  final TabController tabs;
  final String leadCode;
  final String amount;
  final String ownerInitials;
  final List<Lead> sameCustomerLeads;
  final VoidCallback onCall;
  final ValueChanged<Lead> onOpenLead;
  final VoidCallback onAddNote;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        LeadDetailsHeader(
          lead: lead,
          leadCode: leadCode,
          amount: amount,
          ownerInitials: ownerInitials,
          onCall: onCall,
        ),
        Material(
          color: isDark ? scheme.surface : const Color(0xFFF8F9FF),
          child: TabBar(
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
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: tabs,
            children: [
              LeadOverviewTab(
                lead: lead,
                sameCustomerLeads: sameCustomerLeads,
                onOpenLead: onOpenLead,
                showAllCustomerLeadDetails: lead.stage.isClosed,
              ),
              LeadTimelineTab(lead: lead),
              LeadNotesTab(
                history: lead.stageHistory,
                onAddNote: onAddNote,
              ),
              LeadFilesTab(lead: lead),
            ],
          ),
        ),
      ],
    );
  }
}
