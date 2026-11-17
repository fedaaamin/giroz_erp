import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_dashboard_filters_gate.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_date_range_filter_result.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_date_range_type.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_filter_sheet_shell.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_from_to_date_fields.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_safe_selected_id.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrDateRangeFilterSheet extends StatefulWidget {
  const HrDateRangeFilterSheet({
    super.key,
    this.initialDateRangeTypeId,
    this.initialFromDate,
    this.initialToDate,
  });

  final String? initialDateRangeTypeId;
  final DateTime? initialFromDate;
  final DateTime? initialToDate;

  @override
  State<HrDateRangeFilterSheet> createState() => _HrDateRangeFilterSheetState();
}

class _HrDateRangeFilterSheetState extends State<HrDateRangeFilterSheet> {
  String? _dateRangeTypeId;
  DateTime? _fromDate;
  DateTime? _toDate;
  bool _seeded = false;

  @override
  void initState() {
    super.initState();
    _dateRangeTypeId = widget.initialDateRangeTypeId;
    _fromDate = widget.initialFromDate;
    _toDate = widget.initialToDate;
  }

  void _seedFromLookups(HrDashboardFilterLookups lookups) {
    if (_seeded) return;
    _seeded = true;
    setState(() {
      _dateRangeTypeId ??= lookups.dateRangeTypes.isEmpty
          ? null
          : lookups.dateRangeTypes.first.id;
    });
  }

  String? _nameFor(HrDashboardFilterLookups lookups, String? id) {
    if (id == null) return null;
    for (final item in lookups.dateRangeTypes) {
      if (item.id == id) return item.name;
    }
    return null;
  }

  bool _isCustom(HrDashboardFilterLookups lookups) {
    return isCustomDateRangeType(
      id: _dateRangeTypeId,
      name: _nameFor(lookups, _dateRangeTypeId),
    );
  }

  Future<void> _pickDate({required bool from}) async {
    final initial =
        from ? (_fromDate ?? DateTime.now()) : (_toDate ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      if (from) {
        _fromDate = picked;
        if (_toDate != null && _toDate!.isBefore(picked)) {
          _toDate = picked;
        }
      } else {
        _toDate = picked;
        if (_fromDate != null && _fromDate!.isAfter(picked)) {
          _fromDate = picked;
        }
      }
    });
  }

  void _onDateRangeTypeChanged(
    String? value,
    HrDashboardFilterLookups lookups,
  ) {
    setState(() {
      _dateRangeTypeId = value;
      if (!isCustomDateRangeType(
        id: value,
        name: _nameFor(lookups, value),
      )) {
        _fromDate = null;
        _toDate = null;
      }
    });
  }

  HrDateRangeFilterResult? _buildResult(HrDashboardFilterLookups lookups) {
    final id = _dateRangeTypeId;
    if (id == null || id.isEmpty) return null;
    final name = _nameFor(lookups, id);
    if (name == null) return null;
    final custom = isCustomDateRangeType(id: id, name: name);
    return HrDateRangeFilterResult(
      id: id,
      name: name,
      fromDate: custom ? _fromDate : null,
      toDate: custom ? _toDate : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return HrFilterSheetShell(
      title: l10n.filterOptions,
      child: HrDashboardFiltersGate(
        onReady: _seedFromLookups,
        builder: (context, lookups) {
          final safeId = safeSelectedId(
            existingIds: lookups.dateRangeTypes.map((item) => item.id),
            id: _dateRangeTypeId,
          );
          final showCustom = _isCustom(lookups);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HrFilterFieldLabel(l10n.dateRangeType),
              DropdownButtonFormField<String>(
                key: ValueKey(safeId),
                isExpanded: true,
                initialValue: safeId,
                decoration: hrFilterFieldDeco(scheme, isDark),
                hint: Text(l10n.pleaseSelect),
                items: [
                  for (final item in lookups.dateRangeTypes)
                    DropdownMenuItem(
                      value: item.id,
                      child: Text(item.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (value) => _onDateRangeTypeChanged(value, lookups),
              ),
              if (showCustom) ...[
                const SizedBox(height: 12),
                HrFromToDateFields(
                  fromLabel: l10n.fromDate,
                  toLabel: l10n.toDate,
                  fromDate: _fromDate,
                  toDate: _toDate,
                  onPickFrom: () => _pickDate(from: true),
                  onPickTo: () => _pickDate(from: false),
                  decoration: hrFilterFieldDeco(scheme, isDark).copyWith(
                    suffixIcon: Icon(
                      Icons.calendar_today_rounded,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  labelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              HrFilterSheetActions(
                leftLabel: l10n.reset,
                rightLabel: l10n.apply,
                onLeft: () {
                  setState(() {
                    _dateRangeTypeId = lookups.dateRangeTypes.isEmpty
                        ? null
                        : lookups.dateRangeTypes.first.id;
                    _fromDate = null;
                    _toDate = null;
                  });
                },
                onRight: () => Navigator.pop(
                  context,
                  _buildResult(lookups),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
