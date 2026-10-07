import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/claims/crm_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead_move_comment.dart';
import 'package:giroz_erp/features/crm/logic/crm_lead_helpers.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_cubit.dart';
import 'package:giroz_erp/features/crm/logic/lead_history_mapping.dart';
import 'package:giroz_erp/features/crm/data/models/lead_attachment.dart';
import 'package:giroz_erp/features/crm/data/models/lead_customer_key.dart';
import 'package:giroz_erp/features/crm/data/models/lead_notes.dart';
import 'package:giroz_erp/features/crm/ui/screens/add_lead_page.dart';
import 'package:giroz_erp/features/crm/ui/screens/lead_details_page.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_comment_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

mixin LeadDetailsPageActions on State<LeadDetailsPage> {
  TabController get tabs;
  Lead get lead;
  set lead(Lead value);
  List<Lead> get customerLeadPool;
  set customerLeadPool(List<Lead> value);

  bool get canEditOrDelete {
    final claims = context.read<ClaimsCubit>().state;
    if (!CrmClaimAccess.canEditLead(claims, lead)) return false;
    return canEditOrDeleteLead(lead, widget.stages);
  }

  String get leadCode {
    final number = lead.number.trim();
    if (number.isNotEmpty) return number;
    final digits = lead.id.replaceAll(RegExp(r'[^0-9]'), '');
    return '#CRM-${digits.padLeft(5, '0')}';
  }

  List<Lead> get sameCustomerLeads {
    if (!lead.stage.isClosed) return [lead];
    final pool = customerLeadPool.isEmpty ? <Lead>[lead] : customerLeadPool;
    return LeadCustomerKey.siblingsFor(lead, pool);
  }

  String get ownerInitials {
    final parts = lead.owner.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void openRelatedLead(Lead other) {
    if (other.id == lead.id) return;
    if (!CrmClaimAccess.canOpenLeadDetails(context.read<ClaimsCubit>().state)) {
      return;
    }
    Navigator.of(context, rootNavigator: true).pushReplacement(
      AppPageRoute<void>(
        builder: (_) => LeadDetailsPage(
          lead: other,
          onUpdate: widget.onUpdate,
          onLoadDetails: widget.onLoadDetails,
          onAddComment: widget.onAddComment,
          onEditComment: widget.onEditComment,
          onDeleteComment: widget.onDeleteComment,
          onHome: widget.onHome,
          salesPeople: widget.salesPeople,
          customers: widget.customers,
          campaigns: widget.campaigns,
          outsideChannels: widget.outsideChannels,
          stages: widget.stages,
          allLeads: widget.allLeads,
        ),
      ),
    );
  }

  void callLead() {
    final l10n = AppLocalizations.of(context);
    final phone = lead.phone.trim();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            phone.isEmpty ? l10n.crmNoPhone : '${l10n.crmCalling} $phone',
          ),
        ),
      );
  }

  Future<void> openEdit() async {
    if (!canEditOrDelete) return;
    final cubit = context.read<CrmCubit>();
    await cubit.loadCampaignLookups();
    if (!mounted) return;
    await Navigator.of(context, rootNavigator: true).push<void>(
      AppPageRoute<void>(
        builder: (_) => AddLeadPage(
          initialLead: lead,
          onHome: widget.onHome,
          salesPeople: widget.salesPeople,
          customers: widget.customers,
          campaigns: cubit.state.campaigns,
          outsideChannels: cubit.state.outsideChannels,
          onCreated: (updated) async {
            final saved = await widget.onUpdate(updated);
            if (!mounted) return;
            setState(() => lead = saved);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(AppLocalizations.of(context).crmLeadUpdated),
                ),
              );
          },
        ),
      ),
    );
  }

  Future<void> openCommentSheet() async {
    final l10n = AppLocalizations.of(context);
    final submitted = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LeadDetailsCommentSheet(),
    );
    if (submitted == null || !mounted) return;

    final historyId = lead.stageHistory.isEmpty
        ? ''
        : lead.stageHistory.first.historyLineId;
    final addComment = widget.onAddComment;
    if (historyId.isEmpty || addComment == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.crmNoStageHistory)));
      return;
    }

    await addComment(historyId, submitted);
    await _reloadLeadDetails(openNotes: true);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.crmCommentAdded)));
  }

  Future<void> editComment(LeadMoveComment comment) async {
    if (comment.id.trim().isEmpty) return;
    final submitted = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LeadDetailsCommentSheet(initialText: comment.text),
    );
    if (submitted == null || !mounted) return;
    final update = widget.onEditComment;
    if (update == null) return;
    await update(comment.id, submitted);
    await _reloadLeadDetails(openNotes: true);
  }

  Future<void> deleteComment(LeadMoveComment comment) async {
    if (comment.id.trim().isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.crmDeleteNoteTitle),
        content: Text(l10n.crmDeleteNoteBody(LeadNotes.preview(comment.text))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final remove = widget.onDeleteComment;
    setState(() => lead = leadWithoutComment(lead, comment));
    if (remove == null) return;
    try {
      await remove(comment.id);
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
      return;
    }
    if (!mounted) return;
    await _reloadLeadDetails(openNotes: true);
    if (!mounted) return;
    setState(() => lead = leadWithoutComment(lead, comment));
  }

  Future<void> _reloadLeadDetails({required bool openNotes}) async {
    final loader = widget.onLoadDetails;
    final loaded = loader == null ? null : await loader(lead);
    if (!mounted) return;
    setState(() {
      if (loaded != null) {
        lead = loaded.lead;
        if (loaded.customerLeads.isNotEmpty) {
          customerLeadPool = loaded.customerLeads;
        }
      }
      if (openNotes) tabs.index = 2;
    });
  }

  Future<void> deleteNote(int index) async {
    final l10n = AppLocalizations.of(context);
    final entries = LeadNotes.parse(lead.feedbackNotes);
    if (index < 0 || index >= entries.length) return;

    final preview = LeadNotes.preview(entries[index]);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.crmDeleteNoteTitle),
        content: Text(l10n.crmDeleteNoteBody(preview)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.crmNoteRemoved)));
  }

  Future<void> deleteLead() async {
    final claims = context.read<ClaimsCubit>().state;
    if (!CrmClaimAccess.canDeleteLead(claims)) return;
    if (!canEditOrDelete || widget.onDelete == null) return;
    final deleted = await widget.onDelete!(lead);
    if (!mounted || !deleted) return;
    Navigator.of(context).pop();
  }

  Future<void> saveAttachments(List<LeadAttachment> files) async {
    final saved = await widget.onUpdate(lead.copyWith(attachments: files));
    if (!mounted) return;
    setState(() => lead = saved);
  }
}
