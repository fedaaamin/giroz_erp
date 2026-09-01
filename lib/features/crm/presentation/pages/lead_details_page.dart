import 'package:flutter/material.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_customer_key.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_notes.dart';
import 'package:giroz_erp/features/crm/presentation/pages/add_lead_page.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/lead_details_comment_sheet.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/lead_details_header.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/lead_files_tab.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/lead_notes_tab.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/lead_overview_tab.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/lead_details/lead_timeline_tab.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class LeadDetailsPage extends StatefulWidget {
  const LeadDetailsPage({
    super.key,
    required this.lead,
    required this.onUpdate,
    this.onDelete,
    this.onHome,
    this.salesPeople = const [],
    this.allLeads = const [],
  });

  final Lead lead;
  final Future<Lead> Function(Lead lead) onUpdate;
  final Future<bool> Function(Lead lead)? onDelete;
  final VoidCallback? onHome;
  final List<String> salesPeople;
  /// Full CRM lead list — used to show siblings under the same customer.
  final List<Lead> allLeads;

  @override
  State<LeadDetailsPage> createState() => _LeadDetailsPageState();
}

class _LeadDetailsPageState extends State<LeadDetailsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late Lead _lead;

  @override
  void initState() {
    super.initState();
    _lead = widget.lead;
    _tabs = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Lead get lead => _lead;

  String get _leadCode =>
      '#CRM-${lead.id.replaceAll(RegExp(r'[^0-9]'), '').padLeft(5, '0')}';

  List<Lead> get _sameCustomerLeads {
    final pool = widget.allLeads.isEmpty ? <Lead>[lead] : widget.allLeads;
    return LeadCustomerKey.siblingsFor(lead, pool);
  }

  void _openRelatedLead(Lead other) {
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

  String get _ownerInitials {
    final parts = lead.owner.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _call() {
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

  Future<void> _openEdit() async {
    if (!lead.stage.canEditOrDelete) return;
    await Navigator.of(context, rootNavigator: true).push<void>(
      AppPageRoute<void>(
        builder: (_) => AddLeadPage(
          initialLead: _lead,
          onHome: widget.onHome,
          salesPeople: widget.salesPeople,
          onCreated: (lead) async {
            final saved = await widget.onUpdate(lead);
            if (!mounted) return;
            setState(() => _lead = saved);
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

  Future<void> _openCommentSheet() async {
    final l10n = AppLocalizations.of(context);
    final submitted = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LeadDetailsCommentSheet(),
    );
    if (submitted == null || !mounted) return;

    final stamp = DateFormat('dd MMM yyyy • HH:mm').format(DateTime.now());
    final existing = _lead.feedbackNotes?.trim();
    final merged = [
      if (existing != null && existing.isNotEmpty) existing,
      '[$stamp] $submitted',
    ].join('\n\n');

    final saved = await widget.onUpdate(
      _lead.copyWith(feedbackNotes: merged),
    );
    if (!mounted) return;
    setState(() {
      _lead = saved;
      _tabs.index = 2;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.crmCommentAdded)));
  }

  Future<void> _deleteNote(int index) async {
    final l10n = AppLocalizations.of(context);
    final entries = LeadNotes.parse(_lead.feedbackNotes);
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
      _lead.copyWith(
        feedbackNotes: LeadNotes.serialize(next),
        clearFeedback: next.isEmpty,
      ),
    );
    if (!mounted) return;
    setState(() => _lead = saved);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.crmNoteRemoved)));
  }

  Future<void> _deleteLead() async {
    if (!lead.stage.canEditOrDelete || widget.onDelete == null) return;
    final deleted = await widget.onDelete!(lead);
    if (!mounted || !deleted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final amount = NumberFormat('#,##0.00', 'en').format(lead.value);

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton(
          heroTag: null,
          onPressed: _openCommentSheet,
          tooltip: l10n.crmAddComment,
          backgroundColor: AppColors.secondaryBright,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.add_comment_rounded, color: Colors.white),
        ),
        appBar: AppBar(
          backgroundColor: isDark
              ? scheme.surface.withValues(alpha: 0.92)
              : Colors.white.withValues(alpha: 0.95),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leadingWidth: 96,
          leading: Row(
            children: [
              if (widget.onHome != null)
                IconButton(
                  tooltip: l10n.home,
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onHome!();
                  },
                  icon: Icon(Icons.home_outlined, color: scheme.onSurface),
                ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(Icons.arrow_back_rounded, color: scheme.onSurface),
              ),
            ],
          ),
          title: Text(
            lead.company,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.secondary,
            ),
          ),
          actions: [
            if (lead.stage.canEditOrDelete) ...[
              IconButton(
                tooltip: l10n.crmEditLead,
                onPressed: _openEdit,
                icon: Icon(Icons.edit_outlined, color: scheme.onSurfaceVariant),
              ),
              IconButton(
                tooltip: l10n.crmDeleteLead,
                onPressed: _deleteLead,
                icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
              ),
            ],
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(
              height: 1,
              color: scheme.outlineVariant.withValues(alpha: 0.7),
            ),
          ),
        ),
        body: Column(
          children: [
            LeadDetailsHeader(
              lead: lead,
              leadCode: _leadCode,
              amount: amount,
              ownerInitials: _ownerInitials,
              onCall: _call,
            ),
            Material(
              color: isDark ? scheme.surface : const Color(0xFFF8F9FF),
              child: TabBar(
                controller: _tabs,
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
                controller: _tabs,
                children: [
                  LeadOverviewTab(
                    lead: lead,
                    sameCustomerLeads: _sameCustomerLeads,
                    onOpenLead: _openRelatedLead,
                    showAllCustomerLeadDetails: lead.stage.isClosed,
                  ),
                  LeadTimelineTab(lead: lead),
                  LeadNotesTab(
                    notes: lead.feedbackNotes,
                    onAddNote: _openCommentSheet,
                    onDeleteNote: _deleteNote,
                  ),
                  LeadFilesTab(
                    lead: lead,
                    onSaveAttachments: (files) async {
                      final saved = await widget.onUpdate(
                        _lead.copyWith(attachments: files),
                      );
                      if (!mounted) return;
                      setState(() => _lead = saved);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
