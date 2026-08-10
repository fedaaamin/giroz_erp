import 'package:flutter/material.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/presentation/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/add_lead_form_body.dart';
import 'package:giroz_erp/features/profile/presentation/pages/profile_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AddLeadPage extends StatefulWidget {
  const AddLeadPage({
    super.key,
    required this.onCreated,
    this.initialLead,
    this.onHome,
    this.salesPeople = const [],
  });

  /// Persist lead, then page will close.
  final Future<void> Function(Lead lead) onCreated;
  final Lead? initialLead;
  final VoidCallback? onHome;
  final List<String> salesPeople;

  bool get isEditing => initialLead != null;

  @override
  State<AddLeadPage> createState() => _AddLeadPageState();
}

class _AddLeadPageState extends State<AddLeadPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _companyCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _valueCtrl;
  late final TextEditingController _notesCtrl;

  late LeadStage _stage;
  String? _owner;
  late String _source;
  bool _saving = false;

  static const _sources = [
    'Organic Search',
    'Referral',
    'Social Media',
    'Direct Outreach',
    'Event / Conference',
  ];

  static const _defaultSales = [
    'Sherif Hamdy',
    'Laila Hassan',
    'Mostafa Zayed',
    'Admin',
  ];

  List<String> get _salesOptions {
    final set = <String>{..._defaultSales, ...widget.salesPeople};
    final list = set.toList()..sort();
    return list;
  }

  @override
  void initState() {
    super.initState();
    final initial = widget.initialLead;
    _nameCtrl = TextEditingController(text: initial?.name ?? '');
    _companyCtrl = TextEditingController(text: initial?.company ?? '');
    _emailCtrl = TextEditingController(text: initial?.email ?? '');
    _phoneCtrl = TextEditingController(text: initial?.phone ?? '');
    _valueCtrl = TextEditingController(
      text: initial == null || initial.value <= 0
          ? ''
          : initial.value.toStringAsFixed(
              initial.value == initial.value.roundToDouble() ? 0 : 2,
            ),
    );
    _notesCtrl = TextEditingController(text: initial?.feedbackNotes ?? '');
    _stage = initial?.stage ?? LeadStage.lead;
    _owner = initial?.owner;
    _source = initial?.source ?? 'Organic Search';
    if (!_sources.contains(_source)) {
      _source = _sources.first;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _companyCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _valueCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);

    final name = _nameCtrl.text.trim();
    final company = _companyCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    if (name.isEmpty || company.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.crmFieldRequired)));
      return;
    }
    if (!email.contains('@')) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.crmInvalidEmail)));
      return;
    }

    final value = double.tryParse(_valueCtrl.text.trim()) ?? 0;
    final notes = _notesCtrl.text.trim();
    final initial = widget.initialLead;
    final lead = Lead(
      id: initial?.id ?? 'ld_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      company: company,
      source: _source,
      stage: _stage,
      email: email,
      phone: _phoneCtrl.text.trim(),
      owner: (_owner == null || _owner!.trim().isEmpty) ? 'Admin' : _owner!,
      value: value,
      feedbackNotes: notes.isEmpty ? null : notes,
      createdAt: initial?.createdAt ?? DateTime.now(),
      quotationNumber: initial?.quotationNumber,
      rating: initial?.rating ?? 0,
      quotationFrozen: initial?.quotationFrozen ?? false,
      lossReason: initial?.lossReason,
      closeDate: initial?.closeDate,
    );

    setState(() => _saving = true);
    try {
      await widget.onCreated(lead);
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('${l10n.errorGeneric}: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: isDark
              ? scheme.surface.withValues(alpha: 0.92)
              : Colors.white.withValues(alpha: 0.95),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.arrow_back_rounded, color: scheme.onSurface),
          ),
          title: Text(
            widget.isEditing ? l10n.crmEditLead : l10n.crmAddNewLead,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          actions: [
            if (widget.onHome != null)
              IconButton(
                tooltip: l10n.home,
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onHome!();
                },
                icon: Icon(Icons.home_outlined, color: scheme.onSurfaceVariant),
              ),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    AppPageRoute<void>(builder: (_) => const ProfilePage()),
                  );
                },
                customBorder: const CircleBorder(),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.secondary.withValues(alpha: 0.12),
                  child: const Icon(
                    Icons.person,
                    size: 18,
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ),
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
            Expanded(
              child: AddLeadFormBody(
                formKey: _formKey,
                nameCtrl: _nameCtrl,
                companyCtrl: _companyCtrl,
                emailCtrl: _emailCtrl,
                phoneCtrl: _phoneCtrl,
                valueCtrl: _valueCtrl,
                notesCtrl: _notesCtrl,
                stage: _stage,
                owner: _owner,
                source: _source,
                sources: _sources,
                salesOptions: _salesOptions,
                statusLabel: _statusLabel,
                onStageChanged: (v) => setState(() => _stage = v),
                onOwnerChanged: (v) => setState(() => _owner = v),
                onSourceChanged: (v) => setState(() => _source = v),
              ),
            ),
            Material(
              color: isDark
                  ? scheme.surface.withValues(alpha: 0.9)
                  : Colors.white.withValues(alpha: 0.88),
              child: SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: scheme.outlineVariant.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: _saving
                                ? null
                                : () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: scheme.onSurface,
                              side: BorderSide(color: scheme.outlineVariant),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            child: Text(l10n.cancel),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 48,
                          child: FilledButton.icon(
                            onPressed: _saving ? null : _save,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.secondary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            icon: _saving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.save_rounded, size: 20),
                            label: Text(
                              _saving
                                  ? l10n.loading
                                  : (widget.isEditing
                                      ? l10n.save
                                      : l10n.crmSaveLead),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(LeadStage stage) {
    final l10n = AppLocalizations.of(context);
    return switch (stage) {
      LeadStage.lead => l10n.crmStatusNew,
      LeadStage.firstAct => l10n.crmStatusContacted,
      LeadStage.secondAct => l10n.crmStatusQualified,
      LeadStage.quotation => l10n.crmStatusProposal,
      _ => stage.badgeLabel,
    };
  }
}
