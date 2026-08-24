import 'package:flutter/widgets.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/features/crm/domain/entities/deleted_lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/hr/domain/entities/attendance.dart';
import 'package:giroz_erp/features/hr/domain/entities/employee.dart';
import 'package:giroz_erp/features/hr/domain/entities/leave_request.dart';
import 'package:giroz_erp/features/hr/domain/entities/payroll.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/hr_request.dart';
import 'package:giroz_erp/features/profile/domain/entities/user_profile.dart';
import 'package:giroz_erp/features/tasks/domain/entities/board_task.dart';

extension LocalizedEmployeeX on Employee {
  Employee localized(BuildContext context) => copyWith(
        name: name.mock(context),
        department: department.mock(context),
        departmentLabel: departmentLabel.mock(context),
        position: position.mock(context),
        status: status.mock(context),
        contractType: contractType.mock(context),
      );
}

extension LocalizedAttendanceX on Attendance {
  Attendance localized(BuildContext context) => copyWith(
        employeeName: employeeName.mock(context),
        department: department.mock(context),
        status: status.mock(context),
      );
}

extension LocalizedLeaveRequestX on LeaveRequest {
  LeaveRequest localized(BuildContext context) => copyWith(
        employeeName: employeeName.mock(context),
        type: type.mock(context),
        status: status.mock(context),
        reason: reason.mock(context),
      );
}

extension LocalizedPayrollX on PayrollRecord {
  PayrollRecord localized(BuildContext context) => copyWith(
        employeeName: employeeName.mock(context),
        status: status.mock(context),
      );
}

extension LocalizedHrRequestX on HrRequest {
  HrRequest localized(BuildContext context) => HrRequest(
        id: id,
        code: code,
        employeeName: employeeName.mock(context),
        department: department.mock(context),
        type: type.mock(context),
        status: status,
        description: description.mock(context),
        metaKind: metaKind,
        metaLabel: metaLabel.mock(context),
        requestedOn: requestedOn.mock(context),
        italicNote: italicNote,
        initials: initials,
      );
}

extension LocalizedBoardTaskX on BoardTask {
  BoardTask localized(BuildContext context) => copyWith(
        title: title.mock(context),
        description: description.mock(context),
        priority: priority.mock(context),
        dueDate: dueDate.mock(context),
        assignees: mockL10nList(context, assignees),
        categoryPath: categoryPath.mock(context),
        subtasks: [
          for (final s in subtasks)
            TaskSubItem(
              title: s.title.mock(context),
              description: s.description.mock(context),
              status: s.status,
              priority: s.priority.mock(context),
              date: s.date.mock(context),
            ),
        ],
      );
}

extension LocalizedUserProfileX on UserProfile {
  UserProfile localized(BuildContext context) => copyWith(
        displayName: displayName.mock(context),
        fullName: fullName.mock(context),
        address: address.mock(context),
        role: role.mock(context),
      );
}

extension LocalizedLeadX on Lead {
  Lead localized(BuildContext context) => copyWith(
        name: name.mock(context),
        company: company.mock(context),
        source: source.mock(context),
        owner: owner.mock(context),
      );
}

extension LocalizedDeletedLeadX on DeletedLead {
  DeletedLead localized(BuildContext context) => copyWith(
        name: name.mock(context),
        company: company.mock(context),
        deletionReason: deletionReason.mock(context),
        assignedTo: assignedTo.mock(context),
        source: source.mock(context),
      );
}
