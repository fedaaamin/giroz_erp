import 'package:flutter/material.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/presentation/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_source_channel.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_source_filter.dart';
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
    this.customers = const [],
  });

  /// Persist lead, then page will close.
  final Future<void> Function(Lead lead) onCreated;
  final Lead? initialLead;
  final VoidCallback? onHome;
  final List<String> salesPeople;
  final List<String> customers;

  bool get isEditing => initialLead != null;

  @override
  State<AddLeadPage> createState() => _AddLeadPageState();
}

class _AddLeadPageState extends State<AddLeadPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _valueCtrl;
  late final TextEditingController _notesCtrl;

  late LeadStage _stage;
  String? _customer;
  String? _owner;
  late LeadSourceFilter _sourceFilter;
  String? _campaignName;
  LeadSourceChannel? _campaignChannel;
  LeadSourceChannel? _outsideChannel;
  bool _saving = false;

  static const _campaignNames = [
    'Organic Search',
    'Referral',
    'Website',
    'LinkedIn',
    'Events',
    'Social Media',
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

  List<String> get _customerOptions {
    final initialCompany = widget.initialLead?.company.trim();
    final set = <String>{
      ...widget.customers.where((e) => e.trim().isNotEmpty),
      if (initialCompany != null && initialCompany.isNotEmpty) initialCompany,
    };
    final list = set.toList()..sort();
    return list;
  }

  @override
  void initState() {
    super.initState();
    final initial = widget.initialLead;
    _nameCtrl = TextEditingController(text: initial?.name ?? '');
    _valueCtrl = TextEditingController(
      text: initial == null || initial.value <= 0
          ? ''
          : initial.value.toStringAsFixed(
              initial.value == initial.value.roundToDouble() ? 0 : 2,
            ),
    );
    _notesCtrl = TextEditingController(text: initial?.feedbackNotes ?? '');
    _stage = initial?.stage ?? LeadStage.lead;
    _customer = initial?.company;
    _owner = initial?.owner;
    final initialSource = initial?.source ?? '';
    if (LeadSourceFilter.outside.matches(initialSource)) {
      _sourceFilter = LeadSourceFilter.outside;
      _outsideChannel = _matchChannel(initialSource);
    } else if (LeadSourceFilter.campaign.matches(initialSource)) {
      _sourceFilter = LeadSourceFilter.campaign;
      _campaignName = _matchCampaign(initialSource);
      _campaignChannel = _matchChannel(initialSource);
    } else {
      _sourceFilter = LeadSourceFilter.other;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _valueCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);

    final name = _nameCtrl.text.trim();
    final company = (_customer ?? '').trim();
    if (name.isEmpty || company.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.crmFieldRequired)));
      return;
    }

    final value = double.tryParse(_valueCtrl.text.trim()) ?? 0;
    final notes = _notesCtrl.text.trim();
    final initial = widget.initialLead;
    final safeEmail = initial?.email.trim().isNotEmpty == true
        ? initial!.email.trim()
        : '${name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '.')}@lead.local';
    final source = _buildSourceValue();
    final lead = Lead(
      id: initial?.id ?? 'ld_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      company: company,
      source: source,
      stage: _stage,
      email: safeEmail,
      phone: initial?.phone ?? '',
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
                customer: _customer,
                customers: _customerOptions,
                valueCtrl: _valueCtrl,
                notesCtrl: _notesCtrl,
                owner: _owner,
                sourceFilter: _sourceFilter,
                campaignName: _campaignName,
                campaignChannel: _campaignChannel,
                outsideChannel: _outsideChannel,
                campaignNames: _campaignNames,
                salesOptions: _salesOptions,
                onCustomerChanged: (v) => setState(() => _customer = v),
                onOwnerChanged: (v) => setState(() => _owner = v),
                onSourceChanged: (v) => setState(() {
                  _sourceFilter = v;
                  _campaignName = null;
                  _campaignChannel = null;
                  _outsideChannel = null;
                }),
                onCampaignNameChanged: (v) => setState(() => _campaignName = v),
                onCampaignChannelChanged: (v) =>
                    setState(() => _campaignChannel = v),
                onOutsideChannelChanged: (v) =>
                    setState(() => _outsideChannel = v),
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

  String _buildSourceValue() {
    return switch (_sourceFilter) {
      LeadSourceFilter.campaign => _buildCampaignSource(),
      LeadSourceFilter.outside => _buildOutsideSource(),
      LeadSourceFilter.other => 'Other',
    };
  }

  String _buildCampaignSource() {
    final campaign = (_campaignName ?? '').trim();
    final channel = _outsideChannelLabel(_campaignChannel);
    if (campaign.isEmpty && channel.isEmpty) return 'Campaign';
    if (campaign.isEmpty) return 'Campaign - $channel';
    if (channel.isEmpty) return campaign;
    return '$campaign - $channel';
  }

  String _buildOutsideSource() {
    final channel = _outsideChannelLabel(_outsideChannel);
    if (channel.isEmpty) return 'Direct Outreach';
    return 'Direct Outreach - $channel';
  }

  String _outsideChannelLabel(LeadSourceChannel? channel) {
    return switch (channel) {
      LeadSourceChannel.insta => 'Instagram',
      LeadSourceChannel.calls => 'Calls',
      LeadSourceChannel.linkedin => 'LinkedIn',
      null => '',
    };
  }

  String? _matchCampaign(String source) {
    final normalized = source.toLowerCase();
    for (final name in _campaignNames) {
      if (normalized.contains(name.toLowerCase())) return name;
    }
    return null;
  }

  LeadSourceChannel? _matchChannel(String source) {
    for (final channel in LeadSourceChannel.values) {
      if (channel.matches(source)) return channel;
    }
    return null;
  }
}
