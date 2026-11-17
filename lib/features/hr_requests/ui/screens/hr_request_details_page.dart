import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/models/hr_request_card_vm.dart';
import 'package:giroz_erp/features/hr_requests/data/request_attachment_downloader.dart';
import 'package:giroz_erp/features/hr_requests/data/mappers/request_mapper.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_attachment_section.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_details_fact_grid.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_details_notes_card.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_details_review_actions.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_details_section_label.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_details_status_band.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_details_ticket_body.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_details_timeline.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

class HrRequestDetailsPage extends StatelessWidget {
  const HrRequestDetailsPage({
    super.key,
    required this.request,
    this.employeeName,
    this.showReviewActions = false,
  });

  final EmployeeRequest request;
  final String? employeeName;
  final bool showReviewActions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = RequestMapper.statusOf(request);
    final fmt = DateFormat('d MMM yyyy · HH:mm');
    final dateFmt = DateFormat('d MMM yyyy');
    final accent = _statusAccent(status);

    final facts = <({IconData icon, String label, String value})>[
      if (request.startDate != null)
        (
          icon: Icons.event_available_rounded,
          label: l10n.startDate,
          value: dateFmt.format(request.startDate!),
        ),
      if (request.endDate != null)
        (
          icon: Icons.event_rounded,
          label: l10n.endDate,
          value: dateFmt.format(request.endDate!),
        ),
      if (request.daysRequested != null)
        (
          icon: Icons.schedule_rounded,
          label: l10n.days,
          value: '${request.daysRequested}',
        ),
      if (request.loanAmount != null)
        (
          icon: Icons.payments_outlined,
          label: l10n.loanAmount,
          value: request.loanAmount!.toStringAsFixed(2),
        ),
      if (request.monthlyRepaymentAmount != null)
        (
          icon: Icons.calendar_month_outlined,
          label: l10n.monthlyRepayment,
          value: request.monthlyRepaymentAmount!.toStringAsFixed(2),
        ),
      if ((request.requestedTime ?? '').trim().isNotEmpty)
        (
          icon: Icons.access_time_rounded,
          label: l10n.requestedTime,
          value: request.requestedTime!.trim(),
        ),
      if (request.minutes != null)
        (
          icon: Icons.timelapse_rounded,
          label: l10n.minutes,
          value: '${request.minutes}',
        ),
      if ((employeeName ?? request.employeeName ?? '').trim().isNotEmpty)
        (
          icon: Icons.person_outline_rounded,
          label: l10n.employee,
          value: (employeeName ?? request.employeeName)!.trim(),
        ),
    ];

    final timeline = <({String title, String subtitle, bool isAlert})>[
      if (request.createdAt != null)
        (
          title: l10n.createdOn,
          subtitle: fmt.format(request.createdAt!.toLocal()),
          isAlert: false,
        ),
      if (request.updatedAt != null)
        (
          title: l10n.updated,
          subtitle: fmt.format(request.updatedAt!.toLocal()),
          isAlert: false,
        ),
      if ((request.approvingManagerName ?? '').trim().isNotEmpty)
        (
          title: l10n.approvingManager,
          subtitle: request.approvingManagerName!.trim(),
          isAlert: false,
        ),
      if ((request.approvingHrName ?? '').trim().isNotEmpty)
        (
          title: l10n.approvingHr,
          subtitle: request.approvingHrName!.trim(),
          isAlert: false,
        ),
      if ((request.rejectionReason ?? '').trim().isNotEmpty)
        (
          title: l10n.rejectionReason,
          subtitle: request.rejectionReason!.trim(),
          isAlert: true,
        ),
      if ((request.rejectedBy ?? '').trim().isNotEmpty)
        (
          title: l10n.rejectedBy,
          subtitle: request.rejectedBy!.trim(),
          isAlert: true,
        ),
    ];

    final attachmentUrl = RequestAttachmentDownloader.resolveUrl(
      request.attachmentUrl,
    );
    final fileName = (request.attachmentFileName ?? '').trim();
    final notes = (request.requestDetails ?? '').trim();
    final typeName = (request.requestTypeName ?? l10n.request).trim();
    final hasAttachment = attachmentUrl != null || fileName.isNotEmpty;

    return Scaffold(
      backgroundColor: isDark ? scheme.surface : AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          l10n.requestDetails,
          style: const TextStyle(color: Colors.white),
         ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          RequestDetailsStatusBand(
            status: status,
            typeName: typeName,
            requestId: request.id,
          ),
          Transform.translate(
            offset: const Offset(0, -20),
            child: RequestDetailsTicketBody(
              accent: accent,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (facts.isNotEmpty) ...[
                    RequestDetailsSectionLabel(
                      label: l10n.summary,
                      accent: accent,
                    ),
                    const SizedBox(height: 12),
                    RequestDetailsFactGrid(items: facts, accent: accent),
                  ],
                  if (notes.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    RequestDetailsNotesCard(notes: notes, accent: accent),
                  ],
                  if (timeline.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    RequestDetailsTimeline(
                      title: l10n.activity,
                      items: timeline,
                      accent: accent,
                    ),
                  ],
                  if (hasAttachment) ...[
                    const SizedBox(height: 20),
                    RequestDetailsSectionLabel(
                      label: l10n.attachments,
                      accent: accent,
                    ),
                    const SizedBox(height: 12),
                    RequestAttachmentSection(
                      url: attachmentUrl,
                      fileName: fileName.isEmpty
                          ? (attachmentUrl != null
                                ? p.basename(Uri.parse(attachmentUrl).path)
                                : l10n.attachments)
                          : fileName,
                      requestId: request.id,
                      compact: true,
                      accent: accent,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
        ],
      ),
      bottomNavigationBar: showReviewActions
          ? RequestDetailsReviewActions(request: request)
          : null,
    );
  }

  static Color _statusAccent(HrRequestStatus status) {
    return switch (status) {
      HrRequestStatus.pending => AppColors.accentAmber,
      HrRequestStatus.approved => AppColors.accentGreen,
      HrRequestStatus.rejected => AppColors.danger,
    };
  }
}
