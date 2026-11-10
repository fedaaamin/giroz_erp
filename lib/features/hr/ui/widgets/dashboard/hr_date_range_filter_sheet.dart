import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/hr/data/models/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr/logic/cubit/hr_dashboard_filters_cubit.dart';
import 'package:giroz_erp/features/hr/logic/cubit/hr_dashboard_filters_state.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_dashboard_sheet_shell.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_date_range_filter_result.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_date_range_from_to_fields.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_date_range_type.dart';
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
  late final HrDashboardFiltersCubit _filtersCubit;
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
    _filtersCubit = sl<HrDashboardFiltersCubit>()..load();
  }

  @override
  void dispose() {
    _filtersCubit.close();
    super.dispose();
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
    final initial = from ? (_fromDate ?? DateTime.now()) : (_toDate ?? DateTime.now());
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

    return BlocProvider.value(
      value: _filtersCubit,
      child: HrDashboardSheetShell(
        title: l10n.filterOptions,
        child: BlocConsumer<HrDashboardFiltersCubit, HrDashboardFiltersState>(
          listener: (context, state) {
            if (state.status == HrDashboardFiltersStatus.ready) {
              _seedFromLookups(state.lookups);
            }
          },
          builder: (context, state) {
            if (state.status == HrDashboardFiltersStatus.loading ||
                state.status == HrDashboardFiltersStatus.initial) {
              return const SizedBox(
                height: 180,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (state.status == HrDashboardFiltersStatus.failure) {
              return SizedBox(
                height: 180,
                child: Center(
                  child: Text(
                    state.errorMessage ?? 'Failed to load dashboard filters',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            final safeId = _safeDateRangeTypeId(
              state.lookups,
              _dateRangeTypeId,
            );
            final showCustom = _isCustom(state.lookups);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HrDashboardFieldLabel(l10n.dateRangeType),
                DropdownButtonFormField<String>(
                  key: ValueKey(safeId),
                  isExpanded: true,
                  initialValue: safeId,
                  decoration: hrDashboardFieldDeco(scheme, isDark),
                  hint: Text(l10n.pleaseSelect),
                  items: [
                    for (final item in state.lookups.dateRangeTypes)
                      DropdownMenuItem(
                        value: item.id,
                        child: Text(item.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (value) =>
                      _onDateRangeTypeChanged(value, state.lookups),
                ),
                if (showCustom) ...[
                  const SizedBox(height: 12),
                  HrDateRangeFromToFields(
                    fromDate: _fromDate,
                    toDate: _toDate,
                    onPickFrom: () => _pickDate(from: true),
                    onPickTo: () => _pickDate(from: false),
                  ),
                ],
                const SizedBox(height: 20),
                HrDashboardSheetActions(
                  leftLabel: l10n.reset,
                  rightLabel: l10n.apply,
                  onLeft: () {
                    setState(() {
                      _dateRangeTypeId = state.lookups.dateRangeTypes.isEmpty
                          ? null
                          : state.lookups.dateRangeTypes.first.id;
                      _fromDate = null;
                      _toDate = null;
                    });
                  },
                  onRight: () => Navigator.pop(
                    context,
                    _buildResult(state.lookups),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

String? _safeDateRangeTypeId(
  HrDashboardFilterLookups lookups,
  String? dateRangeTypeId,
) {
  if (dateRangeTypeId == null) return null;
  for (final item in lookups.dateRangeTypes) {
    if (item.id == dateRangeTypeId) return dateRangeTypeId;
  }
  return null;
}
