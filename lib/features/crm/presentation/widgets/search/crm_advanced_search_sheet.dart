import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_advanced_filters.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_source_channel.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_source_filter.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/search/crm_advanced_search_form.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<LeadAdvancedFilters?> showCrmAdvancedSearchSheet({
  required BuildContext context,
  required LeadAdvancedFilters initial,
  required List<Lead> leads,
}) {
  return showModalBottomSheet<LeadAdvancedFilters>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) => CrmAdvancedSearchSheet(
      initial: initial,
      leads: leads,
    ),
  );
}

class CrmAdvancedSearchSheet extends StatefulWidget {
  const CrmAdvancedSearchSheet({
    super.key,
    required this.initial,
    required this.leads,
  });

  final LeadAdvancedFilters initial;
  final List<Lead> leads;

  @override
  State<CrmAdvancedSearchSheet> createState() => _CrmAdvancedSearchSheetState();
}

class _CrmAdvancedSearchSheetState extends State<CrmAdvancedSearchSheet> {
  late final TextEditingController _searchCtrl;
  String? _salesPerson;
  String? _customer;
  LeadSourceFilter? _source;
  String? _campaignName;
  LeadSourceChannel? _campaignChannel;
  LeadSourceChannel? _outsideChannel;
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.initial.query);
    _salesPerson = widget.initial.salesPerson;
    _customer = widget.initial.customer;
    _source = widget.initial.source;
    _campaignName = widget.initial.campaignName;
    _campaignChannel = widget.initial.campaignChannel;
    _outsideChannel = widget.initial.outsideChannel;
    _fromDate = widget.initial.fromDate;
    _toDate = widget.initial.toDate;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<String> get _salesPersons {
    final set = <String>{};
    for (final lead in widget.leads) {
      if (lead.owner.trim().isNotEmpty) set.add(lead.owner);
    }
    return set.toList()..sort();
  }

  List<String> get _customers {
    final set = <String>{};
    for (final lead in widget.leads) {
      if (lead.company.trim().isNotEmpty) set.add(lead.company);
    }
    return set.toList()..sort();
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
      source: _source,
      campaignName: _source == LeadSourceFilter.campaign ? _campaignName : null,
      campaignChannel:
          _source == LeadSourceFilter.campaign ? _campaignChannel : null,
      outsideChannel:
          _source == LeadSourceFilter.outside ? _outsideChannel : null,
      fromDate: _fromDate,
      toDate: _toDate,
    );
  }

  void _onSourceChanged(LeadSourceFilter? value) {
    setState(() {
      _source = value;
      _campaignName = null;
      _campaignChannel = null;
      _outsideChannel = null;
    });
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
                      child: CrmAdvancedSearchForm(
                        searchCtrl: _searchCtrl,
                        salesPerson: _salesPerson,
                        customer: _customer,
                        source: _source,
                        campaignName: _campaignName,
                        campaignChannel: _campaignChannel,
                        outsideChannel: _outsideChannel,
                        fromDate: _fromDate,
                        toDate: _toDate,
                        salesPersons: _salesPersons,
                        customers: _customers,
                        onSalesPersonChanged: (v) =>
                            setState(() => _salesPerson = v),
                        onCustomerChanged: (v) =>
                            setState(() => _customer = v),
                        onSourceChanged: _onSourceChanged,
                        onCampaignNameChanged: (v) =>
                            setState(() => _campaignName = v),
                        onCampaignChannelChanged: (v) =>
                            setState(() => _campaignChannel = v),
                        onOutsideChannelChanged: (v) =>
                            setState(() => _outsideChannel = v),
                        onPickFrom: _pickFrom,
                        onPickTo: _pickTo,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: FilledButton(
                            onPressed: () =>
                                Navigator.pop(context, _buildFilters()),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.secondary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              l10n.filter.toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: FilledButton(
                            onPressed: () => Navigator.pop(
                              context,
                              LeadAdvancedFilters.empty,
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: isDark
                                  ? scheme.surfaceContainerHigh
                                  : const Color(0xFFE9E7EF),
                              foregroundColor: scheme.onSurface,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              l10n.reset.toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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
