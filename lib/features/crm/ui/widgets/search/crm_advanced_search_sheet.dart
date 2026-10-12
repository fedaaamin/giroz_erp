import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/crm/data/models/lead_filtter/lead_advanced_filters.dart';
import 'package:giroz_erp/features/crm/data/models/lead_filtter/lead_source_lookup.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_cubit.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_state.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/crm_advanced_search_form.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/crm_advanced_search_sheet_actions.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

export 'package:giroz_erp/features/crm/ui/widgets/search/crm_advanced_search_sheet_show.dart';

class CrmAdvancedSearchSheet extends StatefulWidget {
  const CrmAdvancedSearchSheet({
    super.key,
    required this.initial,
  });

  final LeadAdvancedFilters initial;

  @override
  State<CrmAdvancedSearchSheet> createState() => _CrmAdvancedSearchSheetState();
}

class _CrmAdvancedSearchSheetState extends State<CrmAdvancedSearchSheet> {
  late final TextEditingController _searchCtrl;
  late final TextEditingController _fromOtherCtrl;
  String? _salesPerson;
  String? _customer;
  String? _sourceId;
  String? _campaignName;
  String? _campaignChannelId;
  String? _outsideChannelId;
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.initial.query);
    _fromOtherCtrl =
        TextEditingController(text: widget.initial.fromOther ?? '');
    _salesPerson = widget.initial.salesPerson;
    _customer = widget.initial.customer;
    _sourceId = widget.initial.sourceId;
    _campaignName = widget.initial.campaignName;
    _campaignChannelId = widget.initial.campaignChannelId;
    _outsideChannelId = widget.initial.outsideChannelId;
    _fromDate = widget.initial.fromDate;
    _toDate = widget.initial.toDate;
    if (LeadSourceLookup.needsCampaignLookups(_sourceId)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<CrmCubit>().loadCampaignLookups();
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _fromOtherCtrl.dispose();
    super.dispose();
  }

  void _loadCampaignsIfNeeded() {
    context.read<CrmCubit>().loadCampaignLookups();
  }

  Future<void> _pickFrom() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fromDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _fromDate = picked;
      if (_toDate != null && _toDate!.isBefore(picked)) {
        _toDate = picked;
      }
    });
  }

  Future<void> _pickTo() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _toDate ?? _fromDate ?? DateTime.now(),
      firstDate: _fromDate ?? DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => _toDate = picked);
  }

  LeadAdvancedFilters _buildFilters() {
    return LeadAdvancedFilters(
      query: _searchCtrl.text.trim(),
      salesPerson: _salesPerson,
      customer: _customer,
      sourceId: _sourceId,
      campaignName:
          LeadSourceLookup.isCampaign(_sourceId) ? _campaignName : null,
      campaignChannelId: LeadSourceLookup.isCampaign(_sourceId)
          ? _campaignChannelId
          : null,
      outsideChannelId:
          LeadSourceLookup.isOutside(_sourceId) ? _outsideChannelId : null,
      fromOther: LeadSourceLookup.isOther(_sourceId)
          ? _fromOtherCtrl.text.trim()
          : null,
      fromDate: _fromDate,
      toDate: _toDate,
    );
  }

  void _onSourceChanged(String? value) {
    setState(() {
      _sourceId = value;
      _campaignName = null;
      _campaignChannelId = null;
      _outsideChannelId = null;
      if (!LeadSourceLookup.isOther(value)) {
        _fromOtherCtrl.clear();
      }
    });
    if (LeadSourceLookup.needsCampaignLookups(value)) {
      _loadCampaignsIfNeeded();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final surface = isDark ? scheme.surface : const Color(0xFFF9F9FF);

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 520,
            maxHeight: MediaQuery.sizeOf(context).height * 0.92,
          ),
          child: Material(
            color: surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: scheme.outlineVariant.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.crmAdvancedSearch,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? scheme.onSurface
                                : AppColors.onSurface,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      child: BlocBuilder<CrmCubit, CrmState>(
                        builder: (context, state) {
                          return CrmAdvancedSearchForm(
                            searchCtrl: _searchCtrl,
                            salesPerson: _salesPerson,
                            customer: _customer,
                            sourceId: _sourceId,
                            leadSources: state.lookups.leadSourceLookUp,
                            campaignName: _campaignName,
                            campaignChannelId: _campaignChannelId,
                            campaigns: state.campaigns,
                            outsideChannelId: _outsideChannelId,
                            outsideChannels: state.outsideChannels,
                            fromOtherCtrl: _fromOtherCtrl,
                            fromDate: _fromDate,
                            toDate: _toDate,
                            salesPersons: state.lookups.salesUsers,
                            customers: state.lookups.customers,
                            onSalesPersonChanged: (v) =>
                                setState(() => _salesPerson = v),
                            onCustomerChanged: (v) =>
                                setState(() => _customer = v),
                            onSourceChanged: _onSourceChanged,
                            onCampaignNameChanged: (v) => setState(() {
                              _campaignName = v;
                              _campaignChannelId = null;
                            }),
                            onCampaignChannelChanged: (v) =>
                                setState(() => _campaignChannelId = v),
                            onOutsideChannelChanged: (v) =>
                                setState(() => _outsideChannelId = v),
                            onPickFrom: _pickFrom,
                            onPickTo: _pickTo,
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  CrmAdvancedSearchSheetActions(
                    isDark: isDark,
                    scheme: scheme,
                    onApply: () => Navigator.pop(context, _buildFilters()),
                    onReset: () => Navigator.pop(
                      context,
                      LeadAdvancedFilters.empty,
                    ),
                  ),
                  SizedBox(height: MediaQuery.paddingOf(context).bottom + 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
