import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_dashboard_filters_gate.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_date_range_type.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_payslip_filter_fields.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_payslip_filter_result.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_filter_sheet_shell.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrPayslipFilterSheet extends StatefulWidget {
  const HrPayslipFilterSheet({
    super.key,
    this.initialDateRangeTypeId,
    this.initialEmployeeId,
    this.initialFromDate,
    this.initialToDate,
  });

  final String? initialDateRangeTypeId;
  final String? initialEmployeeId;
  final DateTime? initialFromDate;
  final DateTime? initialToDate;

  @override
  State<HrPayslipFilterSheet> createState() => _HrPayslipFilterSheetState();
}

class _HrPayslipFilterSheetState extends State<HrPayslipFilterSheet> {
  String? _dateRangeTypeId;
  String? _employeeId;
  DateTime? _fromDate;
  DateTime? _toDate;
  bool _seeded = false;

  @override
  void initState() {
    super.initState();
    _dateRangeTypeId = widget.initialDateRangeTypeId;
    _employeeId = widget.initialEmployeeId;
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

  HrPayslipFilterResult _buildResult(HrDashboardFilterLookups lookups) {
    final dateRangeTypeName = _nameFor(lookups, _dateRangeTypeId);
    final custom = isCustomDateRangeType(
      id: _dateRangeTypeId,
      name: dateRangeTypeName,
    );

    String? employeeName;
    for (final item in lookups.employees) {
      if (item.id == _employeeId) {
        employeeName = item.name;
        break;
      }
    }

    return HrPayslipFilterResult(
      dateRangeTypeId: _dateRangeTypeId,
      dateRangeTypeName: dateRangeTypeName,
      employeeId: _employeeId,
      employeeName: employeeName,
      fromDate: custom ? _fromDate : null,
      toDate: custom ? _toDate : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return HrFilterSheetShell(
      title: l10n.filterOptions,
      child: HrDashboardFiltersGate(
        onReady: _seedFromLookups,
        builder: (context, lookups) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HrPayslipFilterFields(
                key: ValueKey(
                  '${_dateRangeTypeId}_${_employeeId}_${_fromDate}_$_toDate',
                ),
                lookups: lookups,
                dateRangeTypeId: _dateRangeTypeId,
                employeeId: _employeeId,
                fromDate: _fromDate,
                toDate: _toDate,
                onDateRangeType: (value) =>
                    _onDateRangeTypeChanged(value, lookups),
                onEmployee: (value) => setState(() => _employeeId = value),
                onPickFrom: () => _pickDate(from: true),
                onPickTo: () => _pickDate(from: false),
              ),
              const SizedBox(height: 20),
              HrFilterSheetActions(
                leftLabel: l10n.reset,
                rightLabel: l10n.apply,
                onLeft: () {
                  setState(() {
                    _dateRangeTypeId = lookups.dateRangeTypes.isEmpty
                        ? null
                        : lookups.dateRangeTypes.first.id;
                    _employeeId = null;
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
