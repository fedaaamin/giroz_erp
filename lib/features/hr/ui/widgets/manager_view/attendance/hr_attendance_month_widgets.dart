import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';


class HrAttendanceStatChip extends StatelessWidget {
  const HrAttendanceStatChip({super.key, 
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}


class HrDayDetailCard extends StatelessWidget {
  const HrDayDetailCard({super.key, required this.record});

  final Attendance record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pending = !record.hasCheckedOut;
    final dayLabel = DateFormat('EEEE, MMM d').format(record.date);
    final statusColor = switch (record.status.toLowerCase()) {
      'late' => AppColors.accentAmber,
      'absent' => AppColors.danger,
      _ => AppColors.accentGreen,
    };
    final duration = _durationLabel(record);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? scheme.surfaceContainerHigh.withValues(alpha: 0.75)
            : Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF004AC6).withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  dayLabel,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: isDark ? scheme.onSurface : AppColors.onSurface,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  record.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: HrMiniTime(
                  label: l10n.entryTime,
                  value: record.checkIn,
                  color: AppColors.accentGreen,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: HrMiniTime(
                  label: l10n.exitTime,
                  value: pending ? '--:--:--' : record.checkOut!,
                  color: pending
                      ? scheme.onSurfaceVariant
                      : AppColors.accentGreen,
                  muted: pending,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: HrMiniTime(
                  label: l10n.durationLabel,
                  value: duration,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${l10n.department}: ${record.department.mock(context)}',
            style: TextStyle(
              fontSize: 12,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  static String _durationLabel(Attendance record) {
    if (!record.hasCheckedOut) return '00:00:00';
    final inSec = _toSeconds(record.checkIn);
    final outSec = _toSeconds(record.checkOut!);
    if (inSec == null || outSec == null) return '00:00:00';
    var diff = outSec - inSec;
    if (diff < 0) diff += 24 * 3600;
    final h = diff ~/ 3600;
    final m = (diff % 3600) ~/ 60;
    final s = diff % 60;
    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  static int? _toSeconds(String raw) {
    if (raw.trim().isEmpty || raw == '-') return null;
    final parts = raw.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    final s = parts.length > 2 ? int.tryParse(parts[2]) ?? 0 : 0;
    return h * 3600 + m * 60 + s;
  }
}


class HrMiniTime extends StatelessWidget {
  const HrMiniTime({super.key, 
    required this.label,
    required this.value,
    required this.color,
    this.muted = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: muted ? 0.06 : 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
