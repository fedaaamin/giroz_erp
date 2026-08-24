import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/domain/entities/attendance.dart';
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
    final duration = _durationOf(record);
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
                    child: _DurationBadge(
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
                    child: _TimeBox(
                      label: 'ENTRY',
                      time: _formatClock(record.checkIn),
                      background: _entryBg,
                      border: _entryBorder,
                      labelColor: _entryLabel,
                      timeColor: _entryText,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TimeBox(
                      label: 'EXIT',
                      time: pendingExit
                          ? '--:--:--'
                          : _formatClock(record.checkOut!),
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

  static String _formatClock(String raw) {
    final parts = raw.split(':');
    if (parts.length == 2) return '${parts[0]}:${parts[1]}:00';
    if (parts.length >= 3) {
      return '${parts[0]}:${parts[1]}:${parts[2].padLeft(2, '0')}';
    }
    return raw;
  }

  static _DurationInfo _durationOf(Attendance record) {
    if (!record.hasCheckedOut) {
      return const _DurationInfo(label: '00:00:00', flagged: false);
    }
    final inSec = _toSeconds(record.checkIn);
    final outSec = _toSeconds(record.checkOut!);
    if (inSec == null || outSec == null) {
      return const _DurationInfo(label: '00:00:00', flagged: false);
    }
    var diff = outSec - inSec;
    if (diff < 0) diff += 24 * 3600;
    final flagged = diff > 0 && diff < 300;
    return _DurationInfo(
      label: _secondsLabel(diff),
      flagged: flagged,
    );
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

  static String _secondsLabel(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }
}

class _DurationInfo {
  const _DurationInfo({required this.label, required this.flagged});

  final String label;
  final bool flagged;
}

class _DurationBadge extends StatelessWidget {
  const _DurationBadge({
    required this.duration,
    required this.flagged,
  });

  final String duration;
  final bool flagged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = flagged
        ? AppColors.danger.withValues(alpha: 0.12)
        : const Color(0xFFE7EEFF);
    final fg = flagged ? AppColors.danger : scheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            flagged ? Icons.priority_high_rounded : Icons.timer_outlined,
            size: 14,
            color: fg,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              duration,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'monospace',
                fontWeight: flagged ? FontWeight.w800 : FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeBox extends StatelessWidget {
  const _TimeBox({
    required this.label,
    required this.time,
    required this.background,
    required this.border,
    required this.labelColor,
    required this.timeColor,
    this.dashed = false,
    this.muted = false,
  });

  final String label;
  final String time;
  final Color background;
  final Color border;
  final Color labelColor;
  final Color timeColor;
  final bool dashed;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w800,
              color: labelColor.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              time,
              maxLines: 1,
              style: TextStyle(
                fontSize: 15,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w600,
                color: timeColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
