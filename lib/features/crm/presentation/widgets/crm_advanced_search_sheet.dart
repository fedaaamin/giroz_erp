import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_advanced_filters.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<LeadAdvancedFilters?> showCrmAdvancedSearchSheet({
  required BuildContext context,
  required LeadAdvancedFilters initial,
  required List<Lead> leads,
}) {
  return showModalBottomSheet<LeadAdvancedFilters>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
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
  late final TextEditingController _fromTextCtrl;
  String? _salesPerson;
  String? _customer;
  String? _source;
  String? _channel;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.initial.query);
    _fromTextCtrl = TextEditingController(text: widget.initial.fromText);
    _salesPerson = widget.initial.salesPerson;
    _customer = widget.initial.customer;
    _source = widget.initial.source;
    _channel = widget.initial.channel;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _fromTextCtrl.dispose();
    super.dispose();
  }

  List<String> get _salesPersons {
    final set = <String>{};
    for (final lead in widget.leads) {
      if (lead.owner.trim().isNotEmpty) set.add(lead.owner);
    }
    final list = set.toList()..sort();
    return list;
  }

  List<String> get _customers {
    final set = <String>{};
    for (final lead in widget.leads) {
      if (lead.company.trim().isNotEmpty) set.add(lead.company);
    }
    final list = set.toList()..sort();
    return list;
  }

  List<String> get _sources {
    final set = <String>{};
    for (final lead in widget.leads) {
      if (lead.source.trim().isNotEmpty) set.add(lead.source);
    }
    final list = set.toList()..sort();
    return list;
  }

  static const _channels = [
    'Organic',
    'Referral',
    'LinkedIn',
    'Direct',
    'Search',
    'Events',
  ];

  void _apply() {
    Navigator.of(context).pop(
      LeadAdvancedFilters(
        query: _searchCtrl.text.trim(),
        salesPerson: _salesPerson,
        customer: _customer,
        source: _source,
        fromText: _fromTextCtrl.text.trim(),
        channel: _channel,
      ),
    );
  }

  void _reset() {
    setState(() {
      _searchCtrl.clear();
      _fromTextCtrl.clear();
      _salesPerson = null;
      _customer = null;
      _source = null;
      _channel = null;
    });
    Navigator.of(context).pop(LeadAdvancedFilters.empty);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: scheme.outlineVariant,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.crmAdvancedSearch,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: scheme.onSurface),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              color: scheme.outlineVariant.withValues(alpha: 0.6),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _FieldLabel(l10n.crmSearchLabel),
                    _RoundedTextField(
                      controller: _searchCtrl,
                      hint: l10n.crmSearchHint,
                    ),
                    const SizedBox(height: 16),
                    _FieldLabel(l10n.crmSalesPersons),
                    _RoundedDropdown(
                      value: _salesPerson,
                      hint: l10n.crmSelectSalesPerson,
                      items: _salesPersons,
                      onChanged: (v) => setState(() => _salesPerson = v),
                    ),
                    const SizedBox(height: 16),
                    _FieldLabel(l10n.crmCustomer),
                    _RoundedDropdown(
                      value: _customer,
                      hint: l10n.crmSelectCustomer,
                      items: _customers,
                      onChanged: (v) => setState(() => _customer = v),
                    ),
                    const SizedBox(height: 16),
                    _FieldLabel(l10n.crmSource),
                    _RoundedDropdown(
                      value: _source,
                      hint: l10n.crmSelectSource,
                      items: _sources,
                      onChanged: (v) => setState(() => _source = v),
                    ),
                    const SizedBox(height: 16),
                    _FieldLabel(l10n.crmFromText),
                    _RoundedTextField(
                      controller: _fromTextCtrl,
                      hint: l10n.crmFromTextHint,
                    ),
                    const SizedBox(height: 16),
                    _FieldLabel(l10n.crmChannelsOutCampaign),
                    _RoundedDropdown(
                      value: _channel,
                      hint: l10n.crmSelectChannel,
                      items: _channels,
                      onChanged: (v) => setState(() => _channel = v),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: _reset,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: scheme.onSurface,
                          side: BorderSide(color: scheme.outlineVariant),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        child: Text(l10n.crmResetFilters),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: _apply,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondaryBright,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        child: Text(l10n.crmApplyFilters),
                      ),
                    ),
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

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _RoundedTextField extends StatelessWidget {
  const _RoundedTextField({
    required this.controller,
    required this.hint,
  });

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: scheme.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.secondary, width: 1.4),
        ),
      ),
    );
  }
}

class _RoundedDropdown extends StatelessWidget {
  const _RoundedDropdown({
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
  });

  final String? value;
  final String hint;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final effectiveItems = {
      if (value != null && value!.isNotEmpty) value!,
      ...items,
    }.toList();

    final selected =
        value != null && effectiveItems.contains(value) ? value : null;

    return DropdownButtonFormField<String>(
      key: ValueKey<String?>('dd-$selected'),
      initialValue: selected,
      isExpanded: true,
      icon: Icon(Icons.keyboard_arrow_down_rounded, color: scheme.onSurface),
      hint: Text(
        hint,
        style: TextStyle(color: scheme.onSurfaceVariant),
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: scheme.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.secondary, width: 1.4),
        ),
      ),
      items: effectiveItems
          .map(
            (item) => DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            ),
          )
          .toList(growable: false),
      onChanged: onChanged,
    );
  }
}
