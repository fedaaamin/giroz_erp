import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/attendance/attendance.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/attendance_card_duration.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/attendance_duration_badge.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/attendance_meta_chip.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/attendance_status_chip.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/attendance_time_box.dart';
import 'package:intl/intl.dart';

class AttendanceCard extends StatelessWidget {
  const AttendanceCard({
    super.key,
    required this.record,
    this.onTap,
  });

  final Attendance record;
  final VoidCallback? onTap;

  static const _entryBg = Color(0xFFF0FDF4);
  static const _entryBorder = Color(0xFFDCFCE7);
  static const _entryText = Color(0xFF16A34A);
  static const _entryLabel = Color(0xFF166534);
  static const _exitBg = Color(0xFFF8FAFC);
  static const _exitBorder = Color(0xFFF1F5F9);
  static const _exitLabel = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final duration = HrAttendanceCardDuration.of(record);
    final flagged = duration.flagged;
    final pendingExit = !record.hasCheckedOut;
    final dateLabel = DateFormat('d/M/ yyyy').format(record.date);
    final expected = (record.expectedHours ?? '').trim();
    final late = record.lateMinutes ?? 0;
    final statusLabel = record.isOnLeave
        ? 'On Leave'
        : (record.status.trim().isEmpty ? '—' : record.status.trim());

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [scheme.surfaceContainerHigh, scheme.surface]
                : [Colors.white, const Color(0xFFF7FAFF)],
          ),
          color: isDark
              ? scheme.surfaceContainerHigh.withValues(alpha: 0.75)
              : Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? scheme.outline.withValues(alpha: 0.28)
                : Colors.white,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF004AC6).withValues(alpha: 0.07),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record.employeeName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          height: 28 / 20,
                          letterSpacing: -0.3,
                          fontWeight: FontWeight.w800,
                          color: AppColors.secondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              dateLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      HrAttendanceDurationBadge(
                        duration: duration.label,
                        flagged: flagged,
                      ),
                      const SizedBox(height: 6),
                      AttendanceStatusChip(
                        label: statusLabel,
                        onLeave: record.isOnLeave,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: HrAttendanceTimeBox(
                    label: 'ENTRY',
                    time: HrAttendanceCardDuration.formatClock(record.checkIn),
                    status: record.signInStatus,
                    background: _entryBg,
                    border: _entryBorder,
                    labelColor: _entryLabel,
                    timeColor: _entryText,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HrAttendanceTimeBox(
                    label: 'EXIT',
                    time: pendingExit
                        ? '--:--:--'
                        : HrAttendanceCardDuration.formatClock(
                            record.checkOut!,
                          ),
                    status: pendingExit ? null : record.signOutStatus,
                    background: pendingExit ? _exitBg : _entryBg,
                    border: pendingExit ? _exitBorder : _entryBorder,
                    labelColor: pendingExit ? _exitLabel : _entryLabel,
                    timeColor: pendingExit
                        ? const Color(0xFF94A3B8)
                        : _entryText,
                    dashed: pendingExit,
                    muted: pendingExit,
                  ),
                ),
              ],
            ),
            if (expected.isNotEmpty || late > 0) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 30,
                runSpacing:30,
                children: [
                  if (expected.isNotEmpty)
                    AttendanceMetaChip(
                      icon: Icons.schedule_rounded,
                      label:
                          'Expected: ${HrAttendanceCardDuration.formatClock(expected)}',
                    ),
                  AttendanceMetaChip(
                    icon: Icons.timelapse_rounded,
                    label: 'Late: ${late}m',
                    danger: true,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
