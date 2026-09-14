import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/desgin/crm_module_app_bar.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/ticket/crm_ticket_actions.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/ticket/crm_ticket_editor_sheet.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/ticket/crm_ticket_models.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/ticket/crm_tickets_body.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmTicketsPage extends StatefulWidget {
  const CrmTicketsPage({super.key, this.onHome, this.onBackToCrm});

  final VoidCallback? onHome;
  final VoidCallback? onBackToCrm;

  @override
  State<CrmTicketsPage> createState() => _CrmTicketsPageState();
}

class _CrmTicketsPageState extends State<CrmTicketsPage>
    with AutomaticKeepAliveClientMixin {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  String _query = '';
  late List<CrmTicket> _tickets;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _tickets = [
      const CrmTicket(
        id: 't1',
        title: 'Pricing clarification',
        description: 'Customer asked for seat-based pricing breakdown.',
        status: 'Open',
        customer: 'Hana Mansour',
        icon: Icons.confirmation_number_outlined,
      ),
      const CrmTicket(
        id: 't2',
        title: 'Demo reschedule',
        description: 'Prospect requested a new demo slot next week.',
        status: 'In Progress',
        customer: 'Karim Adel',
        icon: Icons.event_available_outlined,
      ),
      const CrmTicket(
        id: 't3',
        title: 'Contract review',
        description: 'Legal review pending on enterprise agreement.',
        status: 'Open',
        customer: 'Maya Said',
        icon: Icons.description_outlined,
        isErrorAccent: true,
      ),
    ];
    _searchFocus.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  List<CrmTicket> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _tickets;
    return _tickets
        .where(
          (t) =>
              t.title.toLowerCase().contains(q) ||
              t.description.toLowerCase().contains(q) ||
              t.customer.toLowerCase().contains(q) ||
              t.status.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }

  Future<void> _openEditor({CrmTicket? existing}) async {
    final draft = await showModalBottomSheet<CrmTicketDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CrmTicketEditorSheet(initial: existing),
    );
    if (draft == null || !mounted) return;

    setState(() {
      if (existing == null) {
        _tickets = [
          CrmTicket(
            id: 't${DateTime.now().millisecondsSinceEpoch}',
            title: draft.title,
            description: draft.description,
            status: draft.status,
            customer: draft.customer,
            icon: draft.icon,
            isErrorAccent: draft.isErrorAccent,
          ),
          ..._tickets,
        ];
      } else {
        _tickets = [
          for (final t in _tickets)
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

  Future<void> _confirmDelete(CrmTicket ticket) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showCrmTicketDeleteDialog(
      context: context,
      ticketTitle: ticket.title,
    );
    if (!ok || !mounted) return;
    setState(() => _tickets = _tickets.where((t) => t.id != ticket.id).toList());
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.crmTicketDeleted)));
  }

  void _showActions(CrmTicket ticket) {
    showCrmTicketActionsSheet(
      context: context,
      ticket: ticket,
      onEdit: () => _openEditor(existing: ticket),
      onDelete: () => _confirmDelete(ticket),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      appBar: CrmModuleAppBar(onHome: widget.onHome),
      body: CrmTicketsBody(
        searchController: _search,
        searchFocus: _searchFocus,
        query: _query,
        items: _filtered,
        onQueryChanged: (v) => setState(() => _query = v),
        onClearQuery: () {
          _search.clear();
          setState(() => _query = '');
        },
        onAdd: () => _openEditor(),
        onOpenTicket: (t) => _openEditor(existing: t),
        onMore: _showActions,
      ),
    );
  }
}
