import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/presentation/pages/crm_tickets_page.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/ticket/crm_ticket_actions.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/ticket/crm_ticket_editor_sheet.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/ticket/crm_ticket_models.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

mixin CrmTicketsPageActions on State<CrmTicketsPage> {
  List<CrmTicket> get tickets;
  set tickets(List<CrmTicket> value);
  String get query;

  List<CrmTicket> get filteredTickets {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return tickets;
    return tickets
        .where(
          (t) =>
              t.title.toLowerCase().contains(q) ||
              t.description.toLowerCase().contains(q) ||
              t.customer.toLowerCase().contains(q) ||
              t.status.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }

  Future<void> openTicketEditor({CrmTicket? existing}) async {
    final draft = await showModalBottomSheet<CrmTicketDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CrmTicketEditorSheet(initial: existing),
    );
    if (draft == null || !mounted) return;

    setState(() {
      if (existing == null) {
        tickets = [
          CrmTicket(
            id: 't${DateTime.now().millisecondsSinceEpoch}',
            title: draft.title,
            description: draft.description,
            status: draft.status,
            customer: draft.customer,
            icon: draft.icon,
            isErrorAccent: draft.isErrorAccent,
          ),
          ...tickets,
        ];
      } else {
        tickets = [
          for (final t in tickets)
            if (t.id == existing.id)
              t.copyWith(
                title: draft.title,
                description: draft.description,
                status: draft.status,
                customer: draft.customer,
                icon: draft.icon,
                isErrorAccent: draft.isErrorAccent,
              )
            else
              t,
        ];
      }
    });

    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            existing == null ? l10n.crmTicketAdded : l10n.crmTicketUpdated,
          ),
        ),
      );
  }

  Future<void> confirmDeleteTicket(CrmTicket ticket) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showCrmTicketDeleteDialog(
      context: context,
      ticketTitle: ticket.title,
    );
    if (!ok || !mounted) return;
    setState(() => tickets = tickets.where((t) => t.id != ticket.id).toList());
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.crmTicketDeleted)));
  }

  void showTicketActions(CrmTicket ticket) {
    showCrmTicketActionsSheet(
      context: context,
      ticket: ticket,
      onEdit: () => openTicketEditor(existing: ticket),
      onDelete: () => confirmDeleteTicket(ticket),
    );
  }
}
