

import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details_item.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart' ;
import 'package:giroz_erp/features/crm/data/models/lookups/crm_pipeline_stageLookup.dart';
import 'package:giroz_erp/features/crm/logic/crm_lead_helpers.dart';
import 'package:giroz_erp/features/crm/logic/lead_history_mapping.dart';
import 'package:giroz_erp/features/crm/ui/mixins/lead_details_page_actions.dart';
import 'package:giroz_erp/features/crm/ui/screens/lead_details_page.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_card/lead_details_app_bar.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_card/lead_details_body.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_item.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class LeadDetailsPageState extends State<LeadDetailsPage>
    with SingleTickerProviderStateMixin, LeadDetailsPageActions {
  late final TabController _tabs;
  late LeadCard _card;
  LeadDetails? _details;
  late LeadDetailsItem _item;
  late bool _detailsLoading;

  @override
  TabController get tabs => _tabs;

  @override
  LeadCard get card => _card;

  @override
  set card(LeadCard value) => _card = value;

  @override
  LeadDetails? get details => _details;

  @override
  set details(LeadDetails? value) => _details = value;

  @override
  LeadDetailsItem get item => _item;

  @override
  set item(LeadDetailsItem value) => _item = value;

  Map<String, CrmPipelineStageLookUp> get stageById =>
      stageByIdMap(widget.stages);

  LeadStage get itemStage =>
      stageById[_item.pipelineStatusId]?.stage ?? LeadStage.lead;

  String get stageLabel {
    final column = stageById[_item.pipelineStatusId];
    if (column != null && column.title.trim().isNotEmpty) return column.title;
    return itemStage.badgeLabel;
  }

  @override
  void initState() {
    super.initState();
    _card = widget.card;
    _item = placeholderItem(_card);
    _detailsLoading = widget.onLoadDetails != null;
    _tabs = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDetails());
  }

  Future<void> _loadDetails() async {
    final loader = widget.onLoadDetails;
    if (loader == null) return;
    try {
      final loaded = await loader(_card);
      if (!mounted) return;
      final focused = historyItemFor(loaded, _card.id) ?? _item;
      setState(() {
        _details = loaded;
        _item = focused;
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
    final amount =
    NumberFormat('#,##0.00', 'en').format(item.amountTargeted);
    final siblings = details?.leads.isNotEmpty == true
        ? details!.leads
        : <LeadDetailsItem>[item];
    final closedTotal = details == null
        ? 0.0
        : closedAmountFromDetails(details: details!, stageById: stageById);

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
          title: item.displayCustomerName,
          canEditOrDelete: canEditOrDelete,
          onHome: widget.onHome,
          onEdit: openEdit,
          onDelete: deleteLead,
        ),
        body: LeadDetailsBody(
          item: item,
          stageLabel: stageLabel,
          quotationNumber: card.quotationNumber,
          isClosed: itemStage.isClosed,
          tabs: _tabs,
          leadCode: leadCode,
          amount: amount,
          ownerInitials: ownerInitials,
          sameCustomerLeads: siblings,
          customerClosedAmount: closedTotal,
          stageById: stageById,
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