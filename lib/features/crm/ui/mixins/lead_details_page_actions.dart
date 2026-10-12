// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/features/claims/crm_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details_item.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_move_comment.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/logic/crm_lead_helpers.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_cubit.dart';
import 'package:giroz_erp/features/crm/logic/lead_history_mapping.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_notes.dart';
import 'package:giroz_erp/features/crm/ui/screens/add_lead_page.dart';
import 'package:giroz_erp/features/crm/ui/screens/lead_details_page.dart';
import 'package:giroz_erp/features/crm/ui/widgets/lead_details/lead_details_card/lead_details_comment_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

mixin LeadDetailsPageActions on State<LeadDetailsPage> {
  TabController get tabs;
  LeadCard get card;
  set card(LeadCard value);
  LeadDetails? get details;
  set details(LeadDetails? value);
  LeadDetailsItem get item;
  set item(LeadDetailsItem value);

  LeadStage get _itemStage {
    final map = stageByIdMap(widget.stages);
    return map[item.pipelineStatusId]?.stage ?? LeadStage.lead;
  }

  bool get canEditOrDelete {
    final claims = context.read<ClaimsCubit>().state;
    if (!CrmClaimAccess.canEditLeadCard(
      claims,
      card,
      stage: _itemStage,
    )) {
      return false;
    }
    return canEditOrDeleteByStatusId(item.pipelineStatusId, widget.stages);
  }

  String get leadCode {
    final number = item.number.trim();
    if (number.isNotEmpty) return number;
    final digits = item.id.replaceAll(RegExp(r'[^0-9]'), '');
    return '#CRM-${digits.padLeft(5, '0')}';
  }

  String get ownerInitials => item.ownerInitial;

  void openRelatedLead(LeadDetailsItem other) {
    if (other.id == item.id) return;
    if (!CrmClaimAccess.canOpenLeadDetails(context.read<ClaimsCubit>().state)) {
      return;
    }
    Navigator.of(context, rootNavigator: true).pushReplacement(
      AppPageRoute<void>(
        builder: (_) => LeadDetailsPage(
          card: leadCardFromDetailsItem(other),
          onUpdate: widget.onUpdate,
          onLoadDetails: widget.onLoadDetails,
          onAddComment: widget.onAddComment,
          onEditComment: widget.onEditComment,
          onDeleteComment: widget.onDeleteComment,
          onDelete: widget.onDelete,
          onHome: widget.onHome,
          salesPeople: widget.salesPeople,
          customers: widget.customers,
          campaigns: widget.campaigns,
          outsideChannels: widget.outsideChannels,
          stages: widget.stages,
        ),
      ),
    );
  }

  Future<void> callLead() async {
    final l10n = AppLocalizations.of(context);
    final phone = (item.customerPhone.trim().isNotEmpty
            ? item.customerPhone
            : (details?.customerPhone ?? ''))
        .trim();
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.crmNoPhone)));
      return;
    }

    final dialNumber = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (dialNumber.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.crmNoPhone)));
      return;
    }

    final opened = await launchUrl(Uri.parse('tel:$dialNumber'));
    if (!mounted) return;
    if (opened) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${l10n.crmCalling} $phone')),
      );
  }

  Future<void> openEdit() async {
    if (!canEditOrDelete) return;
    final cubit = context.read<CrmCubit>();
    await cubit.loadCampaignLookups();
    if (!mounted) return;
    final seeded = await cubit.loadLeadForEdit(card);
    if (!mounted) return;
    await Navigator.of(context, rootNavigator: true).push<void>(
      AppPageRoute<void>(
        builder: (_) => AddLeadPage(
          initialRequest: seeded,
          onHome: widget.onHome,
          salesPeople: widget.salesPeople,
          customers: widget.customers,
          campaigns: cubit.state.campaigns,
          outsideChannels: cubit.state.outsideChannels,
          leadSources: cubit.state.lookups.leadSourceLookUp,
          onCreated: (updated) async {
            await widget.onUpdate(updated);
            if (!mounted) return;
            await _reloadLeadDetails(openNotes: false);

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

    final historyId =
        item.moves.isEmpty ? '' : item.moves.first.historyLineId;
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
    setState(() => item = itemWithoutComment(item, comment));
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
  }

  Future<void> _reloadLeadDetails({required bool openNotes}) async {
    final loader = widget.onLoadDetails;
    final loaded = loader == null ? null : await loader(card);
    if (!mounted) return;
    setState(() {
      if (loaded != null) {
        details = loaded;
        item = historyItemFor(loaded, card.id) ?? item;
      }
      if (openNotes) tabs.index = 2;
    });
  }

  Future<void> deleteNote(int index) async {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.crmNoteRemoved)));
  }

  Future<void> deleteLead() async {
    final claims = context.read<ClaimsCubit>().state;
    if (!CrmClaimAccess.canDeleteLead(claims)) return;
    if (!canEditOrDelete || widget.onDelete == null) return;
    final deleted = await widget.onDelete!(item.id);
    if (!mounted || !deleted) return;
    Navigator.of(context).pop();
  }
}
