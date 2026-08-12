import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_advanced_filters.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_source_channel.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_source_filter.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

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

  String _channelLabel(LeadSourceChannel channel, AppLocalizations l10n) =>
      switch (channel) {
        LeadSourceChannel.insta => l10n.crmChannelInsta,
        LeadSourceChannel.calls => l10n.crmChannelCalls,
        LeadSourceChannel.linkedin => l10n.crmChannelLinkedIn,
      };

  Widget _sourceDropdown<T>({
    required T? value,
    required InputDecoration decoration,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    required ColorScheme scheme,
    required bool isDark,
  }) {
    return Theme(
      data: Theme.of(context).copyWith(
        canvasColor:
            isDark ? scheme.surfaceContainerHigh : const Color(0xFFF0F4F8),
        highlightColor: AppColors.secondaryBright,
        focusColor: AppColors.secondaryBright.withValues(alpha: 0.2),
      ),
      child: DropdownButtonFormField<T>(
        initialValue: value,
        isExpanded: true,
        dropdownColor:
            isDark ? scheme.surfaceContainerHigh : const Color(0xFFF0F4F8),
        borderRadius: BorderRadius.circular(12),
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: scheme.onSurfaceVariant,
        ),
        decoration: decoration,
        hint: Text(
          hint,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        items: items,
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final surface = isDark ? scheme.surface : const Color(0xFFF9F9FF);
    final dateFmt = DateFormat.yMMMd();

    InputDecoration fieldDeco(String hint) => InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: isDark ? scheme.surfaceContainerLowest : Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        );

    String sourceLabel(LeadSourceFilter filter) => switch (filter) {
          LeadSourceFilter.campaign => l10n.crmSourceCampaign,
          LeadSourceFilter.outside => l10n.crmSourceOutside,
          LeadSourceFilter.other => l10n.crmSourceOther,
        };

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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 4),
                          _FieldLabel(l10n.crmSearchLabel),
                          TextField(
                            controller: _searchCtrl,
                            textInputAction: TextInputAction.next,
                            decoration: fieldDeco(l10n.crmSearchHint).copyWith(
                              suffixIcon: const Icon(Icons.search_rounded),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _FieldLabel(l10n.crmSalesPersons),
                          DropdownButtonFormField<String?>(
                            initialValue: _salesPerson,
                            isExpanded: true,
                            decoration: fieldDeco(l10n.crmSelectSalesPerson),
                            items: [
                              DropdownMenuItem(
                                value: null,
                                child: Text(
                                  l10n.crmSelectSalesPerson,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              ..._salesPersons.map(
                                (person) => DropdownMenuItem(
                                  value: person,
                                  child: Text(
                                    person,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (v) =>
                                setState(() => _salesPerson = v),
                          ),
                          const SizedBox(height: 12),
                          _FieldLabel(l10n.crmCustomer),
                          DropdownButtonFormField<String?>(
                            initialValue: _customer,
                            isExpanded: true,
                            decoration: fieldDeco(l10n.crmSelectCustomer),
                            items: [
                              DropdownMenuItem(
                                value: null,
                                child: Text(
                                  l10n.crmSelectCustomer,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              ..._customers.map(
                                (customer) => DropdownMenuItem(
                                  value: customer,
                                  child: Text(
                                    customer,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (v) => setState(() => _customer = v),
                          ),
                          const SizedBox(height: 12),
                          _FieldLabel(l10n.crmSource),
                          _sourceDropdown<LeadSourceFilter?>(
                            value: _source,
                            scheme: scheme,
                            isDark: isDark,
                            decoration: fieldDeco(l10n.crmSelectSource),
                            hint: l10n.crmSelectSource,
                            items: [
                              DropdownMenuItem(
                                value: null,
                                child: Text(
                                  l10n.crmSelectSource,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              ...LeadSourceFilter.values.map(
                                (filter) => DropdownMenuItem(
                                  value: filter,
                                  child: Text(
                                    sourceLabel(filter),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: _onSourceChanged,
                          ),
                          if (_source == LeadSourceFilter.campaign) ...[
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      _FieldLabel(l10n.crmSourceCampaign),
                                      _sourceDropdown<String?>(
                                        value: _campaignName,
                                        scheme: scheme,
                                        isDark: isDark,
                                        decoration:
                                            fieldDeco(l10n.pleaseSelect),
                                        hint: l10n.pleaseSelect,
                                        items: [
                                          DropdownMenuItem(
                                            value: null,
                                            child: Text(
                                              l10n.pleaseSelect,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          ...LeadAdvancedFilters.campaignNames
                                              .map(
                                            (name) => DropdownMenuItem(
                                              value: name,
                                              child: Text(
                                                name,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ),
                                        ],
                                        onChanged: (v) => setState(
                                          () => _campaignName = v,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      _FieldLabel(l10n.crmCampaignChannel),
                                      _sourceDropdown<LeadSourceChannel?>(
                                        value: _campaignChannel,
                                        scheme: scheme,
                                        isDark: isDark,
                                        decoration:
                                            fieldDeco(l10n.pleaseSelect),
                                        hint: l10n.pleaseSelect,
                                        items: [
                                          DropdownMenuItem(
                                            value: null,
                                            child: Text(
                                              l10n.pleaseSelect,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          ...LeadSourceChannel.values.map(
                                            (channel) => DropdownMenuItem(
                                              value: channel,
                                              child: Text(
                                                _channelLabel(channel, l10n),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ),
                                        ],
                                        onChanged: (v) => setState(
                                          () => _campaignChannel = v,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (_source == LeadSourceFilter.outside) ...[
                            const SizedBox(height: 12),
                            _FieldLabel(l10n.crmChannelsOutCampaign),
                            _sourceDropdown<LeadSourceChannel?>(
                              value: _outsideChannel,
                              scheme: scheme,
                              isDark: isDark,
                              decoration: fieldDeco(l10n.pleaseSelect),
                              hint: l10n.pleaseSelect,
                              items: [
                                DropdownMenuItem(
                                  value: null,
                                  child: Text(
                                    l10n.pleaseSelect,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                ...LeadSourceChannel.values.map(
                                  (channel) => DropdownMenuItem(
                                    value: channel,
                                    child: Text(
                                      _channelLabel(channel, l10n),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (v) =>
                                  setState(() => _outsideChannel = v),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _FieldLabel(l10n.crmFromDate),
                                    _DateField(
                                      value: _fromDate == null
                                          ? null
                                          : dateFmt.format(_fromDate!),
                                      hint: l10n.crmFromDateHint,
                                      fieldDeco: fieldDeco,
                                      onTap: _pickFrom,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _FieldLabel(l10n.crmToDate),
                                    _DateField(
                                      value: _toDate == null
                                          ? null
                                          : dateFmt.format(_toDate!),
                                      hint: l10n.crmToDateHint,
                                      fieldDeco: fieldDeco,
                                      onTap: _pickTo,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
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

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.value,
    required this.hint,
    required this.fieldDeco,
    required this.onTap,
  });

  final String? value;
  final String hint;
  final InputDecoration Function(String hint) fieldDeco;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        decoration: fieldDeco(hint).copyWith(
          suffixIcon: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Icon(
              Icons.calendar_month_outlined,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
          ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 36,
            minHeight: 36,
          ),
        ),
        child: Text(
          value ?? hint,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            color: value == null ? scheme.onSurfaceVariant : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}
