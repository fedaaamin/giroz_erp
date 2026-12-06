import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Slim start → due footer for task cards.
class AllTaskDateRange extends StatelessWidget {
  const AllTaskDateRange({
    super.key,
    required this.startDate,
    required this.dueDate,
  });

  final String startDate;
  final String dueDate;

  static String? _normalize(String raw) {
    final text = raw.trim();
    if (text.isEmpty || text == '—') return null;
    return text;
  }

  static String _short(String raw) {
    final parts = raw.split(RegExp(r'[-/]'));
    if (parts.length != 3) return raw;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    if (day == null || month == null || month < 1 || month > 12) return raw;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '$day ${months[month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final start = _normalize(startDate);
    final due = _normalize(dueDate);
    if (start == null && due == null) return const SizedBox.shrink();

    final muted = isDark ? Colors.white54 : AppColors.onSurfaceVariant;
    final strong = isDark ? Colors.white : AppColors.onSurface;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : AppColors.backgroundDeep.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.event_available_rounded, size: 16, color: muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${l10n.startDate}  ',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: muted,
                    ),
                  ),
                  TextSpan(
                    text: start == null ? '—' : _short(start),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: strong,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: 1,
            height: 18,
            color: isDark
                ? Colors.white12
                : AppColors.outlineVariant.withValues(alpha: 0.8),
          ),
          const SizedBox(width: 10),
          Icon(Icons.event_rounded, size: 16, color: muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${l10n.dueDate}  ',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: muted,
                    ),
                  ),
                  TextSpan(
                    text: due == null ? '—' : _short(due),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: strong,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
