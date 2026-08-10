import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/deletion_reason.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/crm_module_app_bar.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/crm_reason_card.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/crm_reason_editor_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmReasonsPage extends StatefulWidget {
  const CrmReasonsPage({super.key, this.onHome, this.onBackToCrm});

  final VoidCallback? onHome;
  final VoidCallback? onBackToCrm;

  @override
  State<CrmReasonsPage> createState() => _CrmReasonsPageState();
}

class _CrmReasonsPageState extends State<CrmReasonsPage>
    with AutomaticKeepAliveClientMixin {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  String _query = '';
  late List<DeletionReason> _reasons;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _reasons = _seedReasons();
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

  List<DeletionReason> _seedReasons() {
    return [
      const DeletionReason(
        id: 'r1',
        title: 'Duplicate Entry',
        description:
            'Lead already exists in the CRM database under a different record.',
        icon: Icons.content_copy_rounded,
      ),
      const DeletionReason(
        id: 'r2',
        title: 'Fake Contact Info',
        description:
            'Phone numbers or email addresses are non-functional or obviously fabricated.',
        icon: Icons.error_outline_rounded,
        isErrorAccent: true,
      ),
      const DeletionReason(
        id: 'r3',
        title: 'Not Interested',
        description:
            'Prospect explicitly stated they have no current or future need for the service.',
        icon: Icons.sentiment_dissatisfied_rounded,
      ),
      const DeletionReason(
        id: 'r4',
        title: 'High Price',
        description:
            "The prospect's budget does not align with the entry-level pricing tiers.",
        icon: Icons.sell_outlined,
      ),
      const DeletionReason(
        id: 'r5',
        title: 'Competitor Selection',
        description:
            'Lead has signed with a direct competitor in this market segment.',
        icon: Icons.analytics_outlined,
      ),
      const DeletionReason(
        id: 'r6',
        title: 'Invalid Requirements',
        description:
            'Project scope is outside our operational capacity or core competencies.',
        icon: Icons.rule_rounded,
      ),
    ];
  }

  List<DeletionReason> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _reasons;
    return _reasons
        .where(
          (r) =>
              r.title.toLowerCase().contains(q) ||
              r.description.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }

  Future<void> _openEditor({DeletionReason? existing}) async {
    final result = await showModalBottomSheet<CrmReasonDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CrmReasonEditorSheet(initial: existing),
    );
    if (result == null || !mounted) return;

    setState(() {
      if (existing == null) {
        _reasons = [
          ..._reasons,
          DeletionReason(
            id: 'r${DateTime.now().millisecondsSinceEpoch}',
            title: result.title,
            description: result.description,
            icon: result.icon,
            isErrorAccent: result.isErrorAccent,
          ),
        ];
      } else {
        _reasons = [
          for (final r in _reasons)
            if (r.id == existing.id)
              r.copyWith(
                title: result.title,
                description: result.description,
                icon: result.icon,
                isErrorAccent: result.isErrorAccent,
              )
            else
              r,
        ];
      }
    });

    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            existing == null ? l10n.crmReasonAdded : l10n.crmReasonUpdated,
          ),
        ),
      );
  }

  Future<void> _confirmDelete(DeletionReason reason) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.crmDeleteReasonTitle),
        content: Text(l10n.crmDeleteReasonBody(reason.title)),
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
    setState(() => _reasons = _reasons.where((r) => r.id != reason.id).toList());
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.crmReasonDeleted)));
  }

  void _showActions(DeletionReason reason) {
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
                    _openEditor(existing: reason);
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
                    _confirmDelete(reason);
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
                    readOnly: false,
                    autofocus: false,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.search,
                    onChanged: (value) => setState(() => _query = value),
                    onTap: () => _searchFocus.requestFocus(),
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: l10n.crmSearchReasonsHint,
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
                              tooltip: l10n.cancel,
                              onPressed: () {
                                _search.clear();
                                setState(() => _query = '');
                                _searchFocus.requestFocus();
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
                      disabledBorder: OutlineInputBorder(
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
                      l10n.crmAddReason,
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
                      l10n.crmNoReasonsFound,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final reason = items[index];
                      return CrmReasonCard(
                        reason: reason,
                        onMore: () => _showActions(reason),
                        onTap: () => _openEditor(existing: reason),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
