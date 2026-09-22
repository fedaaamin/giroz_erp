import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_sheet_shell.dart';

class HrFilterSheet extends StatefulWidget {
  const HrFilterSheet({
    super.key,
    required this.title,
    required this.label,
    required this.value,
    required this.options,
    required this.applyLabel,
    required this.cancelLabel,
  });

  final String title;
  final String label;
  final String value;
  final List<String> options;
  final String applyLabel;
  final String cancelLabel;

  @override
  State<HrFilterSheet> createState() => _HrFilterSheetState();
}

class _HrFilterSheetState extends State<HrFilterSheet> {
  late String _value;

  @override
  void initState() {
    super.initState();
    _value = widget.value;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return HrDashboardSheetShell(
      title: widget.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HrDashboardFieldLabel(widget.label),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _value,
            decoration: hrDashboardFieldDeco(scheme, isDark),
            items: widget.options
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _value = v);
            },
          ),
          const SizedBox(height: 20),
          HrDashboardSheetActions(
            leftLabel: widget.cancelLabel,
            rightLabel: widget.applyLabel,
            onLeft: () => Navigator.pop(context),
            onRight: () => Navigator.pop(context, _value),
          ),
        ],
      ),
    );
  }
}
