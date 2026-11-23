import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/claims/crm_claim_access.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_campaign_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/CrmLookupModel.dart';
import 'package:giroz_erp/features/crm/data/models/lead_filter/lead_source_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/lead_write_request.dart';
import 'package:giroz_erp/features/crm/ui/widgets/add_lead/add_lead_actions_bar.dart';
import 'package:giroz_erp/features/crm/ui/widgets/add_lead/add_lead_app_bar.dart';
import 'package:giroz_erp/features/crm/ui/widgets/add_lead/add_lead_form_body.dart';
import 'package:giroz_erp/features/sales/ui/widgets/customer/create_customer_dialog.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AddLeadPage extends StatefulWidget {
  const AddLeadPage({
    super.key,
    required this.onCreated,
    this.initialRequest,
    this.onHome,
    this.customers = const [],
    this.salesPeople = const [],
    this.campaigns = const [],
    this.outsideChannels = const [],
    this.leadSources = const [],
  });

  final Future<void> Function(LeadWriteRequest request) onCreated;
  final LeadWriteRequest? initialRequest;
  final VoidCallback? onHome;
  final List<CrmLookupModel> customers;
  final List<CrmLookupModel> salesPeople;
  final List<CrmCampaignLookup> campaigns;
  final List<CrmLookupModel> outsideChannels;
  final List<CrmLookupModel> leadSources;

  bool get isEditing => initialRequest != null;

  @override
  State<AddLeadPage> createState() => _AddLeadPageState();
}

class _AddLeadPageState extends State<AddLeadPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _valueCtrl;
  late final TextEditingController _fromOtherCtrl;

  String? _customerId;
  late List<CrmLookupModel> _customers;
  String? _ownerId;
  late String _sourceId;
  String? _campaignId;
  String? _campaignChannelId;
  String? _outsideChannelId;
  late int _rating;
  bool _saving = false;
  bool _showErrors = false;

  List<CrmLookupModel> get _sourceOptions =>
      LeadSourceLookup.options(widget.leadSources);

  @override
  void initState() {
    super.initState();
    _customers = List<CrmLookupModel>.from(widget.customers);
    final initial = widget.initialRequest;
    _nameCtrl = TextEditingController(text: initial?.title ?? '');
    _valueCtrl = TextEditingController(
      text: initial == null || initial.amountTargeted <= 0
          ? ''
          : initial.amountTargeted.toStringAsFixed(
              initial.amountTargeted == initial.amountTargeted.roundToDouble()
                  ? 0
                  : 2,
            ),
    );
    _fromOtherCtrl = TextEditingController(text: initial?.fromOther ?? '');
    _customerId = initial?.customerId.isEmpty == true
        ? null
        : initial?.customerId;
    _ownerId = initial?.assignedUserId.isEmpty == true
        ? null
        : initial?.assignedUserId;
    _sourceId =
        LeadSourceLookup.idFromFromSource(initial?.fromSource ?? 0) ??
        LeadSourceLookup.campaignId;
    _campaignId = initial?.campaignId.isEmpty == true
        ? null
        : initial?.campaignId;
    _campaignChannelId = initial?.campaignChannelId.isEmpty == true
        ? null
        : initial?.campaignChannelId;
    _outsideChannelId = initial?.channelId.isEmpty == true
        ? null
        : initial?.channelId;
    _rating = (initial?.rating ?? 0).clamp(0, 3);
  }

  @override
  void didUpdateWidget(covariant AddLeadPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.customers == widget.customers) return;
    _customers = _mergedCustomers(widget.customers);
  }

  List<CrmLookupModel> _mergedCustomers(List<CrmLookupModel> incoming) {
    final incomingIds = {for (final item in incoming) item.id};
    final added = _customers.where((item) => !incomingIds.contains(item.id));
    return [...added, ...incoming];
  }

  Future<void> _openCreateCustomer() async {
    final created = await showCreateCustomerDialog(context);
    if (created == null || !mounted) return;
    setState(() {
      _customers = [
        CrmLookupModel(id: created.id, name: created.name),
        ..._customers.where((item) => item.id != created.id),
      ];
      _customerId = created.id;
    });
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
    final canChangeOwner = CrmClaimAccess.canChangeAssignedUser(
      context.read<ClaimsCubit>().state,
    );
    final ownerEmpty = canChangeOwner && (_ownerId ?? '').isEmpty;
    final campaignRequired = context
        .read<CompanyConfigCubit>()
        .state
        .modules
        .campaignRequired;
    final campaignEmpty =
        campaignRequired &&
        LeadSourceLookup.isCampaign(_sourceId) &&
        ((_campaignId ?? '').isEmpty || (_campaignChannelId ?? '').isEmpty);
    final outsideEmpty =
        LeadSourceLookup.isOutside(_sourceId) &&
        (_outsideChannelId ?? '').isEmpty;
    final otherEmpty =
        LeadSourceLookup.isOther(_sourceId) &&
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
    final initial = widget.initialRequest;
    final canChangeOwner = CrmClaimAccess.canChangeAssignedUser(
      context.read<ClaimsCubit>().state,
    );
    final ownerId = canChangeOwner
        ? _ownerId
        : (initial?.assignedUserId.isNotEmpty == true
              ? initial!.assignedUserId
              : _ownerId);

    final isCampaign = LeadSourceLookup.isCampaign(_sourceId);
    final isOutside = LeadSourceLookup.isOutside(_sourceId);
    final isOther = LeadSourceLookup.isOther(_sourceId);

    final request = LeadWriteRequest(
      id: initial?.id ?? '',
      title: name,
      rating: _rating,
      customerId: _customerId ?? '',
      amountTargeted: value,
      campaignId: isCampaign ? (_campaignId ?? '') : '',
      campaignChannelId: isCampaign ? (_campaignChannelId ?? '') : '',
      channelId: isOutside ? (_outsideChannelId ?? '') : '',
      fromOther: isOther ? _fromOtherCtrl.text.trim() : '',
      fromSource: LeadSourceLookup.toFromSource(_sourceId),
      assignedUserId: ownerId ?? '',
      pipelineStatusId: initial?.pipelineStatusId ?? '',
      quotationNumber: initial?.quotationNumber ?? '',
      isClosed: initial?.isClosed ?? false,
    );

    setState(() => _saving = true);
    try {
      await widget.onCreated(request);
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
                customers: _customers,
                valueCtrl: _valueCtrl,
                fromOtherCtrl: _fromOtherCtrl,
                ownerId: _ownerId,
                sourceId: _sourceId,
                leadSources: _sourceOptions,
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
                onCreateCustomer: _openCreateCustomer,
                onOwnerChanged: (v) => setState(() => _ownerId = v),
                onSourceChanged: (v) => setState(() {
                  _sourceId = v;
                  _campaignId = null;
                  _campaignChannelId = null;
                  _outsideChannelId = null;
                  if (!LeadSourceLookup.isOther(v)) {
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
}
