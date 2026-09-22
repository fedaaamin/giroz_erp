import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_details_documents_section.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_details_employment_section.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_details_leave_stats.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_details_personal_section.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_profile_models.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_profile_header_card.dart';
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
        HrEmployeeDetailsLeaveStats(
          profile: profile,
          l10n: l10n,
          isDark: isDark,
          scheme: scheme,
          onOpenLeave: onOpenLeave,
        ),
        const SizedBox(height: 16),
        HrEmployeeDetailsPersonalSection(
          employee: employee,
          address: address,
          dob: dob,
          l10n: l10n,
          isDark: isDark,
          scheme: scheme,
          onEditPersonal: onEditPersonal,
        ),
        const SizedBox(height: 16),
        HrEmployeeDetailsEmploymentSection(
          profile: profile,
          l10n: l10n,
          isDark: isDark,
          scheme: scheme,
        ),
        const SizedBox(height: 16),
        HrEmployeeDetailsDocumentsSection(
          documents: documents,
          l10n: l10n,
          isDark: isDark,
          scheme: scheme,
          onUploadDoc: onUploadDoc,
          onDownloadDoc: onDownloadDoc,
        ),
      ],
    );
  }
}
