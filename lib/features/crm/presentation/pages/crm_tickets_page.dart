import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/ticket/crm_catalog_card.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/desgin/crm_module_app_bar.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/ticket/crm_ticket_editor_sheet.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/ticket/crm_ticket_models.dart';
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
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.crmDeleteTicketTitle),
        content: Text(l10n.crmDeleteTicketBody(ticket.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _tickets = _tickets.where((t) => t.id != ticket.id).toList());
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.crmTicketDeleted)));
  }

  void _showActions(CrmTicket ticket) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final scheme = Theme.of(context).colorScheme;
        return Container(
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(l10n.edit),
                  onTap: () {
                    Navigator.pop(context);
                    _openEditor(existing: ticket);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.delete_outline, color: scheme.error),
                  title: Text(
                    l10n.delete,
                    style: TextStyle(color: scheme.error),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _confirmDelete(ticket);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = _filtered;

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      appBar: CrmModuleAppBar(onHome: widget.onHome),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                Material(
                  color: isDark ? scheme.surfaceContainerLow : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  child: TextField(
                    controller: _search,
                    focusNode: _searchFocus,
                    enabled: true,
                    textInputAction: TextInputAction.search,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: l10n.crmSearchTicketsHint,
                      hintStyle: TextStyle(color: scheme.outline),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: _searchFocus.hasFocus
                            ? AppColors.secondary
                            : scheme.outline,
                      ),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _search.clear();
                                setState(() => _query = '');
                              },
                              icon: Icon(
                                Icons.close_rounded,
                                color: scheme.outline,
                              ),
                            ),
                      filled: true,
                      fillColor: Colors.transparent,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: scheme.outlineVariant),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: scheme.outlineVariant),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.secondary,
                          width: 1.5,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: () => _openEditor(),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(
                      l10n.crmAddTicket,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      l10n.crmNoTicketsFound,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final ticket = items[index];
                      return CrmCatalogCard(
                        title: ticket.title.mock(context),
                        description:
                            '${ticket.customer.mock(context)} • ${ticket.status.mock(context)}\n${ticket.description.mock(context)}',
                        icon: ticket.icon,
                        isErrorAccent: ticket.isErrorAccent,
                        onMore: () => _showActions(ticket),
                        onTap: () => _openEditor(existing: ticket),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
