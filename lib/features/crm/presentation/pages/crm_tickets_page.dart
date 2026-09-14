import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/presentation/mixins/crm_tickets_page_actions.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/desgin/crm_module_app_bar.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/ticket/crm_ticket_models.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/ticket/crm_tickets_body.dart';

class CrmTicketsPage extends StatefulWidget {
  const CrmTicketsPage({super.key, this.onHome, this.onBackToCrm});

  final VoidCallback? onHome;
  final VoidCallback? onBackToCrm;

  @override
  State<CrmTicketsPage> createState() => _CrmTicketsPageState();
}

class _CrmTicketsPageState extends State<CrmTicketsPage>
    with AutomaticKeepAliveClientMixin, CrmTicketsPageActions {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  String _query = '';
  late List<CrmTicket> _tickets;

  @override
  bool get wantKeepAlive => true;

  @override
  List<CrmTicket> get tickets => _tickets;

  @override
  set tickets(List<CrmTicket> value) => _tickets = value;

  @override
  String get query => _query;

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
        items: filteredTickets,
        onQueryChanged: (v) => setState(() => _query = v),
        onClearQuery: () {
          _search.clear();
          setState(() => _query = '');
        },
        onAdd: () => openTicketEditor(),
        onOpenTicket: (t) => openTicketEditor(existing: t),
        onMore: showTicketActions,
      ),
    );
  }
}
