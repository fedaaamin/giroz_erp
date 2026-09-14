import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_detail_field.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_details_section_card.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_document_row.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_profile_models.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_info_mini_card.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_leave_stat_card.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_profile_header_card.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_role_history_table.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrEmployeeDetailsBody extends StatelessWidget {
  const HrEmployeeDetailsBody({
    super.key,
    required this.employee,
    required this.location,
    required this.address,
    required this.dob,
    required this.documents,
    required this.avatarBytes,
    required this.busy,
    required this.onEditPhoto,
    required this.onMessage,
    required this.onExportCv,
    required this.onEditPersonal,
    required this.onUploadDoc,
    required this.onDownloadDoc,
    required this.onOpenLeave,
  });

  final Employee employee;
  final String location;
  final String address;
  final DateTime dob;
  final List<HrDocItem> documents;
  final Uint8List? avatarBytes;
  final bool busy;
  final VoidCallback onEditPhoto;
  final VoidCallback onMessage;
  final VoidCallback onExportCv;
  final VoidCallback onEditPersonal;
  final VoidCallback onUploadDoc;
  final void Function(HrDocItem doc) onDownloadDoc;
  final void Function({required bool remaining}) onOpenLeave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final profile = HrEmployeeProfileView.of(employee);
    final joinFmt = DateFormat('MMM d, yyyy');
    final dobFmt = DateFormat('MMMM d, yyyy');

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        HrProfileHeaderCard(
          employee: employee.localized(context),
          location: location.mock(context),
          joinLabel: joinFmt.format(employee.hireDate),
          avatarBytes: avatarBytes,
          isDark: isDark,
          scheme: scheme,
          onEditPhoto: onEditPhoto,
          onMessage: onMessage,
          onExportCv: busy ? null : onExportCv,
        ),
        const SizedBox(height: 16),
        HrLeaveStatCard(
          icon: Icons.calendar_today_rounded,
          iconBg: const Color(0xFFD5E3FC),
          iconColor: const Color(0xFF57657A),
          label: l10n.totalLeaveTaken,
          value: l10n.daysCount(profile.leaveTaken),
          valueColor: isDark ? scheme.onSurface : AppColors.onSurface,
          isDark: isDark,
          scheme: scheme,
          onTap: () => onOpenLeave(remaining: false),
        ),
        const SizedBox(height: 12),
        HrLeaveStatCard(
          icon: Icons.event_available_rounded,
          iconBg: const Color(0xFF2563EB),
          iconColor: Colors.white,
          label: l10n.remainingBalance,
          value: l10n.daysCount(profile.leaveBalance),
          valueColor: AppColors.secondary,
          isDark: isDark,
          scheme: scheme,
          onTap: () => onOpenLeave(remaining: true),
        ),
        const SizedBox(height: 16),
        HrDetailsSectionCard(
          title: l10n.personalDetails,
          isDark: isDark,
          scheme: scheme,
          trailing: TextButton.icon(
            onPressed: onEditPersonal,
            icon: const Icon(Icons.edit_rounded, size: 18),
            label: Text(l10n.edit),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.secondary,
            ),
          ),
          child: Column(
            children: [
              HrDetailField(
                label: l10n.fullName,
                value: employee.name.mock(context),
                scheme: scheme,
              ),
              HrDetailField(
                label: l10n.emailAddress,
                value: employee.email,
                scheme: scheme,
              ),
              HrDetailField(
                label: l10n.phoneNumber,
                value: employee.phone ?? '—',
                scheme: scheme,
              ),
              HrDetailField(
                label: l10n.dateOfBirth,
                value: dobFmt.format(dob),
                scheme: scheme,
              ),
              HrDetailField(
                label: l10n.residentialAddress,
                value: address.mock(context),
                scheme: scheme,
                isLast: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        HrDetailsSectionCard(
          title: l10n.employmentInfo,
          isDark: isDark,
          scheme: scheme,
          child: Column(
            children: [
              HrInfoMiniCard(
                icon: Icons.work_outline_rounded,
                label: l10n.employmentType,
                isDark: isDark,
                scheme: scheme,
                child: Text(
                  profile.employmentType.mock(context),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? scheme.onSurface : AppColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              HrInfoMiniCard(
                icon: Icons.event_available_outlined,
                label: l10n.probationStatus,
                isDark: isDark,
                scheme: scheme,
                child: Text(
                  profile.probationStatus.mock(context),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? scheme.onSurface : AppColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              HrInfoMiniCard(
                icon: Icons.supervisor_account_outlined,
                label: l10n.reportingManager,
                isDark: isDark,
                scheme: scheme,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor:
                          AppColors.secondary.withValues(alpha: 0.15),
                      child: Text(
                        profile.managerName
                            .split(' ')
                            .take(2)
                            .map((e) => e.isEmpty ? '' : e[0])
                            .join(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        profile.managerName.mock(context),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color:
                              isDark ? scheme.onSurface : AppColors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              HrRoleHistoryTable(
                rows: profile.roleHistory,
                isDark: isDark,
                scheme: scheme,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        HrDetailsSectionCard(
          title: l10n.documents,
          isDark: isDark,
          scheme: scheme,
          trailing: FilledButton.icon(
            onPressed: onUploadDoc,
            icon: const Icon(Icons.upload_rounded, size: 18),
            label: Text(l10n.uploadNew),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          child: Column(
            children: [
              for (var i = 0; i < documents.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                HrDocumentRow(
                  doc: documents[i],
                  scheme: scheme,
                  isDark: isDark,
                  onDownload: () => onDownloadDoc(documents[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
