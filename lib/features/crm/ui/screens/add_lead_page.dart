import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/claims/crm_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/crm/data/models/crm_campaign_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/crm_named_option.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead_source_filter.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/ui/widgets/add_lead/add_lead_actions_bar.dart';
import 'package:giroz_erp/features/crm/ui/widgets/add_lead/add_lead_app_bar.dart';
import 'package:giroz_erp/features/crm/ui/widgets/add_lead/add_lead_form_body.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AddLeadPage extends StatefulWidget {
  const AddLeadPage({
    super.key,
    required this.onCreated,
    this.initialLead,
    this.onHome,
    this.customers = const [],
    this.salesPeople = const [],
    this.campaigns = const [],
    this.outsideChannels = const [],
  });

  final Future<void> Function(Lead lead) onCreated;
  final Lead? initialLead;
  final VoidCallback? onHome;
  final List<CrmNamedOption> customers;
  final List<CrmNamedOption> salesPeople;
  final List<CrmCampaignLookup> campaigns;
  final List<CrmNamedOption> outsideChannels;

  bool get isEditing => initialLead != null;

  @override
  State<AddLeadPage> createState() => _AddLeadPageState();
}

class _AddLeadPageState extends State<AddLeadPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _valueCtrl;
  late final TextEditingController _fromOtherCtrl;

  late LeadStage _stage;
  String? _customerId;
  String? _ownerId;
  late LeadSourceFilter _sourceFilter;
  String? _campaignId;
  String? _campaignChannelId;
  String? _outsideChannelId;
  late int _rating;
  bool _saving = false;
  bool _showErrors = false;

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
    _fromOtherCtrl = TextEditingController(text: initial?.fromOther ?? '');
    _stage = initial?.stage ?? LeadStage.lead;
    _customerId = initial?.customerId.isEmpty == true ? null : initial?.customerId;
    _ownerId =
        initial?.assignedUserId.isEmpty == true ? null : initial?.assignedUserId;
    _sourceFilter = _sourceFrom(initial?.fromSource ?? 0);
    _campaignId = initial?.campaignId.isEmpty == true ? null : initial?.campaignId;
    _campaignChannelId = initial?.campaignChannelId.isEmpty == true
        ? null
        : initial?.campaignChannelId;
    _outsideChannelId =
        initial?.channelId.isEmpty == true ? null : initial?.channelId;
    _rating = (initial?.rating ?? 0).clamp(0, 3);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _valueCtrl.dispose();
    _fromOtherCtrl.dispose();
    super.dispose();
  }

  bool _hasRequiredGaps() {
    final nameEmpty = _nameCtrl.text.trim().isEmpty;
    final customerEmpty = (_customerId ?? '').isEmpty;
    final amountEmpty = _valueCtrl.text.trim().isEmpty;
    final canChangeOwner =
        CrmClaimAccess.canChangeAssignedUser(context.read<ClaimsCubit>().state);
    final ownerEmpty = canChangeOwner && (_ownerId ?? '').isEmpty;
    final campaignEmpty = _sourceFilter == LeadSourceFilter.campaign &&
        ((_campaignId ?? '').isEmpty || (_campaignChannelId ?? '').isEmpty);
    final outsideEmpty = _sourceFilter == LeadSourceFilter.outside &&
        (_outsideChannelId ?? '').isEmpty;
    final otherEmpty = _sourceFilter == LeadSourceFilter.other &&
        _fromOtherCtrl.text.trim().isEmpty;
    return nameEmpty ||
        customerEmpty ||
        amountEmpty ||
        ownerEmpty ||
        campaignEmpty ||
        outsideEmpty ||
        otherEmpty;
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);

    setState(() => _showErrors = true);
    final formOk = _formKey.currentState?.validate() ?? false;
    if (!formOk || _hasRequiredGaps()) {
      return;
    }

    final name = _nameCtrl.text.trim();
    final value = double.tryParse(_valueCtrl.text.trim()) ?? 0;
    final initial = widget.initialLead;
    var customerName = initial?.customerName ?? '';
    for (final item in widget.customers) {
      if (item.id == _customerId) customerName = item.name;
    }
    final canChangeOwner =
        CrmClaimAccess.canChangeAssignedUser(context.read<ClaimsCubit>().state);
    final ownerId = canChangeOwner
        ? _ownerId
        : (initial?.assignedUserId.isNotEmpty == true
            ? initial!.assignedUserId
            : _ownerId);
    var owner = initial?.owner ?? 'Admin';
    for (final item in widget.salesPeople) {
      if (item.id == ownerId) owner = item.name;
    }

    final isCampaign = _sourceFilter == LeadSourceFilter.campaign;
    final isOutside = _sourceFilter == LeadSourceFilter.outside;
    final isOther = _sourceFilter == LeadSourceFilter.other;

    var source = '';
    if (isCampaign) {
      for (final item in widget.campaigns) {
        if (item.id == _campaignId) source = item.title;
      }
    } else if (isOutside) {
      for (final item in widget.outsideChannels) {
        if (item.id == _outsideChannelId) source = item.name;
      }
    } else if (isOther) {
      source = _fromOtherCtrl.text.trim();
    }

    final lead = Lead(
      id: initial?.id ?? '',
      name: name,
      company: initial?.company ?? '',
      customerName: customerName,
      source: source,
      stage: _stage,
      phone: initial?.phone ?? '',
      owner: owner,
      value: value,
      createdAt: initial?.createdAt ?? DateTime.now(),
      quotationNumber: initial?.quotationNumber,
      rating: _rating,
      quotationFrozen: initial?.quotationFrozen ?? false,
      lossReason: initial?.lossReason,
      closeDate: initial?.closeDate,
      customerId: _customerId ?? '',
      pipelineStatusId: initial?.pipelineStatusId ?? '',
      campaignId: isCampaign ? (_campaignId ?? '') : '',
      campaignChannelId: isCampaign ? (_campaignChannelId ?? '') : '',
      channelId: isOutside ? (_outsideChannelId ?? '') : '',
      assignedUserId: ownerId ?? '',
      fromSource: _sourceFilter.sourceId,
      fromOther: isOther ? _fromOtherCtrl.text.trim() : '',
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
    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AddLeadAppBar(
          isEditing: widget.isEditing,
          onHome: widget.onHome,
        ),
        body: Column(
          children: [
            Expanded(
              child: AddLeadFormBody(
                formKey: _formKey,
                nameCtrl: _nameCtrl,
                customerId: _customerId,
                customers: widget.customers,
                valueCtrl: _valueCtrl,
                fromOtherCtrl: _fromOtherCtrl,
                ownerId: _ownerId,
                sourceFilter: _sourceFilter,
                campaignId: _campaignId,
                campaignChannelId: _campaignChannelId,
                outsideChannelId: _outsideChannelId,
                campaigns: widget.campaigns,
                outsideChannels: widget.outsideChannels,
                salesOptions: widget.salesPeople,
                rating: _rating,
                showErrors: _showErrors,
                canChangeOwner: CrmClaimAccess.canChangeAssignedUser(
                  context.read<ClaimsCubit>().state,
                ),
                onCustomerChanged: (v) => setState(() => _customerId = v),
                onOwnerChanged: (v) => setState(() => _ownerId = v),
                onSourceChanged: (v) => setState(() {
                  _sourceFilter = v;
                  _campaignId = null;
                  _campaignChannelId = null;
                  _outsideChannelId = null;
                  if (v != LeadSourceFilter.other) {
                    _fromOtherCtrl.clear();
                  }
                }),
                onCampaignChanged: (v) => setState(() {
                  _campaignId = v;
                  _campaignChannelId = null;
                }),
                onCampaignChannelChanged: (v) =>
                    setState(() => _campaignChannelId = v),
                onOutsideChannelChanged: (v) =>
                    setState(() => _outsideChannelId = v),
                onRatingChanged: (v) => setState(() => _rating = v),
              ),
            ),
            AddLeadActionsBar(
              saving: _saving,
              isEditing: widget.isEditing,
              onSave: _save,
            ),
          ],
        ),
      ),
    );
  }

  LeadSourceFilter _sourceFrom(int value) {
    if (value <= 0) return LeadSourceFilter.campaign;
    final index = value - 1;
    if (index < 0 || index >= LeadSourceFilter.values.length) {
      return LeadSourceFilter.other;
    }
    return LeadSourceFilter.values[index];
  }
}
