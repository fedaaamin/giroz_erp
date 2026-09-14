import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/request_mapper.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/details/request_attachment_section.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/details/request_details_rows_card.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/details/request_details_summary_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

class HrRequestDetailsPage extends StatelessWidget {
  const HrRequestDetailsPage({
    super.key,
    required this.request,
    this.employeeName,
  });

  final EmployeeRequest request;
  final String? employeeName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = RequestMapper.statusOf(request);
    final fmt = DateFormat('yyyy-MM-dd HH:mm');
    final dateFmt = DateFormat('yyyy-MM-dd');

    final rows = <(String, String)>[
      ('ID', '${request.id ?? '—'}'),
      ('Type', request.requestTypeName ?? '${request.requestType ?? '—'}'),
      ('Status', request.statusName ?? status.name),
      if ((request.requestDetails ?? '').trim().isNotEmpty)
        ('Details', request.requestDetails!.trim()),
      if (request.createdAt != null)
        ('Created', fmt.format(request.createdAt!.toLocal())),
      if (request.updatedAt != null)
        ('Updated', fmt.format(request.updatedAt!.toLocal())),
      if (request.startDate != null)
        ('Start date', dateFmt.format(request.startDate!)),
      if (request.endDate != null)
        ('End date', dateFmt.format(request.endDate!)),
      if (request.daysRequested != null)
        ('Days requested', '${request.daysRequested}'),
      if (request.loanAmount != null)
        ('Loan amount', request.loanAmount!.toStringAsFixed(2)),
      if (request.monthlyRepaymentAmount != null)
        (
          'Monthly repayment',
          request.monthlyRepaymentAmount!.toStringAsFixed(2),
        ),
      if ((request.requestedTime ?? '').trim().isNotEmpty)
        ('Requested time', request.requestedTime!.trim()),
      if (request.minutes != null) ('Minutes', '${request.minutes}'),
      if ((request.approvingManagerName ?? '').trim().isNotEmpty)
        ('Approving manager', request.approvingManagerName!.trim()),
      if ((request.approvingHrName ?? '').trim().isNotEmpty)
        ('Approving HR', request.approvingHrName!.trim()),
      if ((request.rejectionReason ?? '').trim().isNotEmpty)
        ('Rejection reason', request.rejectionReason!.trim()),
      if ((request.rejectedBy ?? '').trim().isNotEmpty)
        ('Rejected by', request.rejectedBy!.trim()),
      if ((employeeName ?? '').trim().isNotEmpty)
        ('Employee', employeeName!.trim()),
    ];

    final attachmentUrl = resolveRequestAttachmentUrl(request.attachmentUrl);
    final fileName = (request.attachmentFileName ?? '').trim();

    return Scaffold(
      backgroundColor: isDark ? scheme.surface : const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Text(l10n.requestDetails),
        backgroundColor: isDark ? scheme.surface : Colors.white,
        foregroundColor: AppColors.secondary,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          RequestDetailsSummaryCard(request: request, status: status),
          const SizedBox(height: 12),
          RequestDetailsRowsCard(rows: rows),
          if (attachmentUrl != null || fileName.isNotEmpty) ...[
            const SizedBox(height: 12),
            RequestAttachmentSection(
              url: attachmentUrl,
              fileName: fileName.isEmpty
                  ? (attachmentUrl != null
                      ? p.basename(Uri.parse(attachmentUrl).path)
                      : 'attachment')
                  : fileName,
              requestId: request.id,
            ),
          ],
        ],
      ),
    );
  }
}
