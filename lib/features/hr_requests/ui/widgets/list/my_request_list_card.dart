import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr/ui/widgets/hr_ui.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/my_request_list_attachment_pill.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/my_request_list_meta_col.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/my_request_list_status_chip.dart';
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
    final dateFmt = DateFormat('d/M/yyyy');
    final duration = request.daysRequested;
    final comment = (request.requestDetails ?? '').trim();
    final fileName = (request.attachmentFileName ?? '').trim();
    final applied = request.createdAt == null
        ? null
        : dateFmt.format(request.createdAt!.toLocal());

    return InkWell(
      onTap: onDetails,
      borderRadius: BorderRadius.circular(HrUi.radiusMd),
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
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isDark ? scheme.onSurface : AppColors.secondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                MyRequestListStatusChip(label: statusLabel),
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
                    child: MyRequestListMetaCol(
                      icon: Icons.event_available_rounded,
                      label: l10n.startDate,
                      value: _startDateLabel(request, dateFmt),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 42,
                    color: scheme.outlineVariant.withValues(alpha: 0.55),
                  ),
                  Expanded(
                    child: MyRequestListMetaCol(
                      icon: Icons.event_rounded,
                      label: l10n.endDate,
                      value: _endDateLabel(request, dateFmt),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 42,
                    color: scheme.outlineVariant.withValues(alpha: 0.55),
                  ),
                  Expanded(
                    child: MyRequestListMetaCol(
                      icon: Icons.schedule_rounded,
                      label: l10n.days,
                      value: duration?.toString() ?? '—',
                    ),
                  ),
                ],
              ),
            ),
            if (comment.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                "${l10n.details}: $comment",
                style: TextStyle(
                  fontSize: 13,
                  color: scheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ],
            if (fileName.isNotEmpty) ...[
              const SizedBox(height: 10),
              MyRequestListAttachmentPill(fileName: fileName),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    applied == null ? '' : '${l10n.createdOn}: $applied',
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                // if (request.canEditOrCancel && onEdit != null)
                //   IconButton(
                //     tooltip: l10n.edit,
                //     onPressed: onEdit,
                //     icon: const Icon(Icons.edit_outlined, size: 20),
                //     color: AppColors.secondary,
                //   ),
                // if (request.canEditOrCancel && onDelete != null)
                //   IconButton(
                //     tooltip: l10n.delete,
                //     onPressed: onDelete,
                //     icon: const Icon(Icons.delete_outline_rounded, size: 20),
                //     color: scheme.error,
                //   ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _startDateLabel(EmployeeRequest r, DateFormat fmt) {
    if (r.startDate != null) return fmt.format(r.startDate!);
    return '—';
  }

  static String _endDateLabel(EmployeeRequest r, DateFormat fmt) {
    if (r.endDate != null) return fmt.format(r.endDate!);
    return '—';
  }
}
