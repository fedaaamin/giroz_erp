import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_dashboard_sheet_shell.dart';
import 'package:intl/intl.dart';

class HrDateRangeDateField extends StatelessWidget {
  const HrDateRangeDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  static final _dateFmt = DateFormat('yyyy-MM-dd');

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final text = value == null ? '' : _dateFmt.format(value!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HrDashboardFieldLabel(label),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: InputDecorator(
            decoration: hrDashboardFieldDeco(scheme, isDark).copyWith(
              suffixIcon: Icon(
                Icons.calendar_today_rounded,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
            ),
            child: Text(
              text.isEmpty ? '—' : text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: text.isEmpty
                    ? scheme.onSurfaceVariant
                    : scheme.onSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
