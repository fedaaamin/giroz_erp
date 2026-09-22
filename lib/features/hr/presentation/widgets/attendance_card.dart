import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/domain/entities/attendance.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/attendance_card_duration.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/attendance_duration_badge.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/attendance_time_box.dart';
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
    final record = this.record.localized(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final duration = HrAttendanceCardDuration.of(record);
    final flagged = duration.flagged;
    final pendingExit = !record.hasCheckedOut;
    final dateLabel = DateFormat('MMMM d, yyyy').format(record.date);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark
                ? scheme.surfaceContainerHigh.withValues(alpha: 0.75)
                : Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark
                  ? scheme.outlineVariant.withValues(alpha: 0.28)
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
                    child: HrAttendanceDurationBadge(
                      duration: duration.label,
                      flagged: flagged,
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
                          : HrAttendanceCardDuration.formatClock(record.checkOut!),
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
            ],
          ),
        ),
      ),
    );
  }
}
