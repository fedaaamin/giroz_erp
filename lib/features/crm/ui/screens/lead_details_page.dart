import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/crm/data/models/crm_campaign_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/crm_named_option.dart';
import 'package:giroz_erp/features/crm/data/models/crm_pipeline_stage.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead_customer_key.dart';
import 'package:giroz_erp/features/crm/logic/lead_history_mapping.dart';
import 'package:giroz_erp/features/crm/ui/mixins/lead_details_page_actions.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_app_bar.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_body.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class LeadDetailsPage extends StatefulWidget {
  const LeadDetailsPage({
    super.key,
    required this.lead,
    required this.onUpdate,
    this.onLoadDetails,
    this.onAddComment,
    this.onEditComment,
    this.onDeleteComment,
    this.onDelete,
    this.onHome,
    this.salesPeople = const [],
    this.customers = const [],
    this.campaigns = const [],
    this.outsideChannels = const [],
    this.stages = const [],
    this.allLeads = const [],
  });

  final Lead lead;
  final Future<Lead> Function(Lead lead) onUpdate;
  final Future<LoadedLeadDetails> Function(Lead lead)? onLoadDetails;
  final Future<void> Function(String historyLineId, String comment)?
  onAddComment;
  final Future<void> Function(String commentId, String commentText)?
  onEditComment;
  final Future<void> Function(String commentId)? onDeleteComment;
  final Future<bool> Function(Lead lead)? onDelete;
  final VoidCallback? onHome;
  final List<CrmNamedOption> salesPeople;
  final List<CrmNamedOption> customers;
  final List<CrmCampaignLookup> campaigns;
  final List<CrmNamedOption> outsideChannels;
  final List<CrmPipelineStage> stages;

  /// Full CRM lead list — used to show siblings under the same customer.
  final List<Lead> allLeads;

  @override
  State<LeadDetailsPage> createState() => _LeadDetailsPageState();
}

class _LeadDetailsPageState extends State<LeadDetailsPage>
    with SingleTickerProviderStateMixin, LeadDetailsPageActions {
  late final TabController _tabs;
  late Lead _lead;
  late List<Lead> _customerLeads;
  late bool _detailsLoading;

  @override
  TabController get tabs => _tabs;

  @override
  Lead get lead => _lead;

  @override
  set lead(Lead value) => _lead = value;

  @override
  List<Lead> get customerLeadPool => _customerLeads;

  @override
  set customerLeadPool(List<Lead> value) => _customerLeads = value;

  @override
  void initState() {
    super.initState();
    _lead = widget.lead;
    _customerLeads = const [];
    _detailsLoading = widget.onLoadDetails != null;
    _tabs = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDetails());
  }

  Future<void> _loadDetails() async {
    final loader = widget.onLoadDetails;
    if (loader == null) return;
    try {
      final loaded = await loader(_lead);
      if (!mounted) return;
      setState(() {
        _lead = loaded.lead;
        _customerLeads = loaded.customerLeads;
        _detailsLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _detailsLoading = false);
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final amount = NumberFormat('#,##0.00', 'en').format(lead.value);

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton(
          heroTag: null,
          onPressed: openCommentSheet,
          tooltip: l10n.crmAddComment,
          backgroundColor: AppColors.secondaryBright,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.add_comment_rounded, color: Colors.white),
        ),
        appBar: LeadDetailsAppBar(
          title: lead.displayCustomerName,
          canEditOrDelete: canEditOrDelete,
          onHome: widget.onHome,
          onEdit: openEdit,
          onDelete: deleteLead,
        ),
        body: LeadDetailsBody(
          lead: lead,
          tabs: _tabs,
          leadCode: leadCode,
          amount: amount,
          ownerInitials: ownerInitials,
          sameCustomerLeads: sameCustomerLeads,
          customerClosedAmount: LeadCustomerKey.totalForCustomer(
            widget.allLeads,
            LeadCustomerKey.closedAmountId(lead),
          ),
          detailsLoading: _detailsLoading,
          onCall: callLead,
          onOpenLead: openRelatedLead,
          onAddNote: openCommentSheet,
          onEditComment: editComment,
          onDeleteComment: deleteComment,
        ),
      ),
    );
  }
}
