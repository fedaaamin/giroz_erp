import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_attendance_filter_field_deco.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_filter_sheet_shell.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_from_to_date_fields.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrDateFilterResult {
  const HrDateFilterResult({
    this.startDate,
    this.endDate,
    this.reset = false,
  });

  final DateTime? startDate;
  final DateTime? endDate;
  final bool reset;
}

class HrDateFilterSheet extends StatefulWidget {
  const HrDateFilterSheet({
    super.key,
    this.startDate,
    this.endDate,
  });

  final DateTime? startDate;
  final DateTime? endDate;

  @override
  State<HrDateFilterSheet> createState() => _HrDateFilterSheetState();
}

class _HrDateFilterSheetState extends State<HrDateFilterSheet> {
  DateTime? _start;
  DateTime? _end;

  @override
  void initState() {
    super.initState();
    _start = widget.startDate;
    _end = widget.endDate;
  }

  Future<void> _pick({required bool start}) async {
    final initial = start ? _start : _end ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _start = picked;
        if (_end != null && _end!.isBefore(picked)) _end = picked;
      } else {
        _end = picked;
        if (_start != null && _start!.isAfter(picked)) _start = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFmt = DateFormat('yyyy-MM-dd');
    final deco = hrAttendanceFilterFieldDeco(scheme, isDark);

    return HrFilterSheetShell(
      title: l10n.filterLogs,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HrFromToDateFields(
            fromLabel: l10n.startDate,
            toLabel: l10n.endDate,
            fromDate: _start,
            toDate: _end,
            onPickFrom: () => _pick(start: true),
            onPickTo: () => _pick(start: false),
            decoration: deco,
            emptyText: l10n.selectDate,
            dateFormat: dateFmt,
          ),
          const SizedBox(height: 20),
          HrFilterSheetActions(
            leftLabel: l10n.reset,
            rightLabel: l10n.crmApplyFilters,
            onLeft: () => Navigator.pop(
              context,
              const HrDateFilterResult(reset: true),
            ),
            onRight: () => Navigator.pop(
              context,
              HrDateFilterResult(startDate: _start, endDate: _end),
            ),
          ),
        ],
      ),
    );
  }
}
