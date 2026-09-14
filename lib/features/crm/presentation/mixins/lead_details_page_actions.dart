import 'package:flutter/material.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_attachment.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_customer_key.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_notes.dart';
import 'package:giroz_erp/features/crm/presentation/pages/add_lead_page.dart';
import 'package:giroz_erp/features/crm/presentation/pages/lead_details_page.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/lead_details_comment_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

mixin LeadDetailsPageActions on State<LeadDetailsPage> {
  TabController get tabs;
  Lead get lead;
  set lead(Lead value);

  String get leadCode =>
      '#CRM-${lead.id.replaceAll(RegExp(r'[^0-9]'), '').padLeft(5, '0')}';

  List<Lead> get sameCustomerLeads {
    final pool = widget.allLeads.isEmpty ? <Lead>[lead] : widget.allLeads;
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
    Navigator.of(context, rootNavigator: true).pushReplacement(
      AppPageRoute<void>(
        builder: (_) => LeadDetailsPage(
          lead: other,
          onUpdate: widget.onUpdate,
          onHome: widget.onHome,
          salesPeople: widget.salesPeople,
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
    if (!lead.stage.canEditOrDelete) return;
    await Navigator.of(context, rootNavigator: true).push<void>(
      AppPageRoute<void>(
        builder: (_) => AddLeadPage(
          initialLead: lead,
          onHome: widget.onHome,
          salesPeople: widget.salesPeople,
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

    final stamp = DateFormat('dd MMM yyyy • HH:mm').format(DateTime.now());
    final existing = lead.feedbackNotes?.trim();
    final merged = [
      if (existing != null && existing.isNotEmpty) existing,
      '[$stamp] $submitted',
    ].join('\n\n');

    final saved = await widget.onUpdate(
      lead.copyWith(feedbackNotes: merged),
    );
    if (!mounted) return;
    setState(() {
      lead = saved;
      tabs.index = 2;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.crmCommentAdded)));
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

    final next = [...entries]..removeAt(index);
    final saved = await widget.onUpdate(
      lead.copyWith(
        feedbackNotes: LeadNotes.serialize(next),
        clearFeedback: next.isEmpty,
      ),
    );
    if (!mounted) return;
    setState(() => lead = saved);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.crmNoteRemoved)));
  }

  Future<void> deleteLead() async {
    if (!lead.stage.canEditOrDelete || widget.onDelete == null) return;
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
