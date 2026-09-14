import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';


class HrEmployeeProfileView {
  const HrEmployeeProfileView({
    required this.location,
    required this.dateOfBirth,
    required this.address,
    required this.employmentType,
    required this.probationStatus,
    required this.managerName,
    required this.leaveTaken,
    required this.leaveBalance,
    required this.roleHistory,
    required this.documents,
  });

  final String location;
  final DateTime dateOfBirth;
  final String address;
  final String employmentType;
  final String probationStatus;
  final String managerName;
  final int leaveTaken;
  final int leaveBalance;
  final List<HrRoleHistoryRow> roleHistory;
  final List<HrDocItem> documents;

  factory HrEmployeeProfileView.of(Employee e) {
    final year = e.hireDate.year;
    return HrEmployeeProfileView(
      location: 'Cairo, Egypt',
      dateOfBirth: DateTime(1991, 9, 24),
      address: '12 Nile Corniche, Cairo, Egypt',
      employmentType: e.contractType == 'Full-time'
          ? 'Full-Time Permanent'
          : e.contractType,
      probationStatus: 'Completed',
      managerName: 'Julian Thorne',
      leaveTaken: e.leaveTaken,
      leaveBalance: e.leaveBalance,
      roleHistory: [
        HrRoleHistoryRow(
          role: e.position,
          period: '${year + 2} - Present',
          type: 'Promotion',
          highlight: true,
        ),
        HrRoleHistoryRow(
          role: 'HR Coordinator',
          period: '$year - ${year + 2}',
          type: 'New Hire',
          highlight: false,
        ),
      ],
      documents: const [
        HrDocItem(
          name: 'Employment_Contract.pdf',
          meta: 'Mar 12, 2019 • 2.4 MB',
          icon: Icons.picture_as_pdf_rounded,
          tone: HrDocTone.error,
        ),
        HrDocItem(
          name: 'ID_Passport_Copy.pdf',
          meta: 'Mar 14, 2019 • 1.1 MB',
          icon: Icons.description_outlined,
          tone: HrDocTone.secondary,
        ),
        HrDocItem(
          name: 'Degree_Certificate.pdf',
          meta: 'Mar 15, 2019 • 4.2 MB',
          icon: Icons.verified_outlined,
          tone: HrDocTone.primary,
        ),
        HrDocItem(
          name: 'Profile_Photo_HighRes.jpg',
          meta: 'Oct 05, 2023 • 8.9 MB',
          icon: Icons.image_outlined,
          tone: HrDocTone.muted,
        ),
      ],
    );
  }
}


class HrRoleHistoryRow {
  const HrRoleHistoryRow({
    required this.role,
    required this.period,
    required this.type,
    required this.highlight,
  });

  final String role;
  final String period;
  final String type;
  final bool highlight;
}

enum HrDocTone { error, secondary, primary, muted }


class HrDocItem {
  const HrDocItem({
    required this.name,
    required this.meta,
    required this.icon,
    required this.tone,
    this.localPath,
    this.bytes,
  });

  final String name;
  final String meta;
  final IconData icon;
  final HrDocTone tone;
  final String? localPath;
  final Uint8List? bytes;
}
