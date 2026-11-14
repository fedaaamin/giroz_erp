import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/widgets/attendance/hr_attendance_filter_field_deco.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrAttendanceFilterDateFields extends StatelessWidget {
  const HrAttendanceFilterDateFields({
    super.key,
    required this.fromDate,
    required this.toDate,
    required this.dateFmt,
    required this.scheme,
    required this.isDark,
    required this.l10n,
    required this.onPickFrom,
    required this.onPickTo,
  });

  final DateTime? fromDate;
  final DateTime? toDate;
  final DateFormat dateFmt;
  final ColorScheme scheme;
  final bool isDark;
  final AppLocalizations l10n;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;

  @override
  Widget build(BuildContext context) {
    final deco = hrAttendanceFilterFieldDeco(scheme, isDark);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.fromDate,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 48,
                child: InkWell(
                  onTap: onPickFrom,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: deco,
                    child: Text(
                      fromDate == null
                          ? l10n.selectDate
                          : dateFmt.format(fromDate!),
                      style: TextStyle(
                        fontSize: 14,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.toDate,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 48,
                child: InkWell(
                  onTap: onPickTo,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: deco,
                    child: Text(
                      toDate == null
                          ? l10n.selectDate
                          : dateFmt.format(toDate!),
                      style: TextStyle(
                        fontSize: 14,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
