import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/employee_request.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_ui.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class MyRequestListCard extends StatelessWidget {
  const MyRequestListCard({
    super.key,
    required this.request,
    required this.onDetails,
    this.onEdit,
    this.onDelete,
  });

  final EmployeeRequest request;
  final VoidCallback onDetails;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final title = (request.requestTypeName ?? 'Request').trim();
    final statusLabel = (request.statusName ?? 'Pending').trim().isEmpty
        ? 'Pending'
        : request.statusName!.trim();
    final dateFmt = DateFormat('d MMM yyyy');
    final dates = _datesLabel(request, dateFmt);
    final duration = _durationLabel(request);
    final comment = (request.requestDetails ?? '').trim();
    final fileName = (request.attachmentFileName ?? '').trim();
    final applied = request.createdAt == null
        ? null
        : dateFmt.format(request.createdAt!.toLocal());

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: HrUi.glassCard(
        isDark: isDark,
        scheme: scheme,
        radius: HrUi.radiusMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HrUi.iconBubble(icon: _iconFor(title), size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: isDark ? scheme.onSurface : AppColors.secondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ID: ${request.id ?? '—'}',
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _StatusChip(label: statusLabel),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
            decoration: BoxDecoration(
              color: isDark
                  ? scheme.surface.withValues(alpha: 0.35)
                  : const Color(0xFFF0F5FF),
              borderRadius: BorderRadius.circular(HrUi.radiusSm),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _MetaCol(
                    icon: Icons.calendar_today_rounded,
                    label: 'DATES',
                    value: dates,
                  ),
                ),
                Container(
                  width: 1,
                  height: 42,
                  color: scheme.outlineVariant.withValues(alpha: 0.55),
                ),
                Expanded(
                  child: _MetaCol(
                    icon: Icons.schedule_rounded,
                    label: 'DURATION',
                    value: duration,
                  ),
                ),
              ],
            ),
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              '"$comment"',
              style: TextStyle(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: scheme.onSurfaceVariant,
                height: 1.35,
              ),
            ),
          ],
          if (fileName.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.7),
                ),
                color: isDark
                    ? scheme.surface.withValues(alpha: 0.25)
                    : Colors.white.withValues(alpha: 0.7),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.attach_file_rounded,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  applied == null ? '' : 'Applied: $applied',
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (request.canEditOrCancel && onEdit != null)
                IconButton(
                  tooltip: l10n.edit,
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  color: AppColors.secondary,
                ),
              if (request.canEditOrCancel && onDelete != null)
                IconButton(
                  tooltip: l10n.delete,
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  color: scheme.error,
                ),
              OutlinedButton(
                onPressed: onDetails,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.secondary,
                  side: BorderSide(
                    color: AppColors.secondary.withValues(alpha: 0.55),
                  ),
                  backgroundColor: isDark
                      ? scheme.surface.withValues(alpha: 0.2)
                      : Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.details,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(Icons.chevron_right_rounded, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _datesLabel(EmployeeRequest r, DateFormat fmt) {
    if (r.startDate != null && r.endDate != null) {
      return '${fmt.format(r.startDate!)} – ${fmt.format(r.endDate!)}';
    }
    if (r.startDate != null) return fmt.format(r.startDate!);
    if (r.endDate != null) return fmt.format(r.endDate!);
    if (r.createdAt != null) return fmt.format(r.createdAt!.toLocal());
    return '—';
  }

  static String _durationLabel(EmployeeRequest r) {
    if (r.daysRequested != null) return '${r.daysRequested} days';
    if (r.minutes != null) return '${r.minutes} min';
    if ((r.requestedTime ?? '').trim().isNotEmpty) {
      return r.requestedTime!.trim();
    }
    return '—';
  }

  static IconData _iconFor(String type) {
    final t = type.toLowerCase();
    if (t.contains('sick')) return Icons.beach_access_rounded;
    if (t.contains('vacation') || t.contains('annual') || t.contains('leave')) {
      return Icons.event_available_rounded;
    }
    if (t.contains('loan') || t.contains('salary') || t.contains('advance')) {
      return Icons.payments_outlined;
    }
    if (t.contains('resign')) return Icons.logout_rounded;
    return Icons.description_outlined;
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final lower = label.toLowerCase();
    final pending = lower.contains('pend') || lower.contains('wait');
    final approved = lower.contains('approv');
    final rejected = lower.contains('reject') ||
        lower.contains('denied') ||
        lower.contains('cancel');

    final Color bg;
    final Color fg;
    if (approved) {
      bg = const Color(0xFFDCFCE7);
      fg = const Color(0xFF166534);
    } else if (rejected) {
      bg = const Color(0xFFFFDAD6);
      fg = const Color(0xFF93000A);
    } else if (pending) {
      bg = const Color(0xFFFFE8D1);
      fg = const Color(0xFF9A3412);
    } else {
      bg = const Color(0xFFE8F0FE);
      fg = AppColors.secondary;
    }

    return Container(
      constraints: const BoxConstraints(maxWidth: 140),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: fg,
          height: 1.2,
        ),
      ),
    );
  }
}

class _MetaCol extends StatelessWidget {
  const _MetaCol({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Icon(icon, size: 16, color: AppColors.secondary.withValues(alpha: 0.7)),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: scheme.onSurface,
          ),
        ),
      ],
    );
  }
}
