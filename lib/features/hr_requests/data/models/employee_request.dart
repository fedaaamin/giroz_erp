import 'package:equatable/equatable.dart';

class EmployeeRequest extends Equatable {
  const EmployeeRequest({
    this.id,
    this.requestType,
    this.requestTypeName,
    this.status,
    this.statusName,
    this.requestDetails,
    this.createdAt,
    this.updatedAt,
    this.startDate,
    this.endDate,
    this.daysRequested,
    this.loanAmount,
    this.monthlyRepaymentAmount,
    this.requestedTime,
    this.minutes,
    this.approvingManagerName,
    this.approvingHrName,
    this.rejectionReason,
    this.rejectedBy,
    this.attachmentUrl,
    this.attachmentFileName,
    this.employeeId,
    this.employeeName,
  });

  final int? id;
  final int? requestType;
  final String? requestTypeName;
  final int? status;
  final String? statusName;
  final String? requestDetails;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? daysRequested;
  final double? loanAmount;
  final double? monthlyRepaymentAmount;
  final String? requestedTime;
  final int? minutes;
  final String? approvingManagerName;
  final String? approvingHrName;
  final String? rejectionReason;
  final String? rejectedBy;
  final String? attachmentUrl;
  final String? attachmentFileName;
  final String? employeeId;
  final String? employeeName;

  /// Pending / pending manager / pending HR — editable & cancellable.
  bool get canEditOrCancel {
    final code = status;
    if (code == 1 || code == 5) return true;
    final name = (statusName ?? '').toLowerCase();
    return name.contains('pending');
  }

  @override
  List<Object?> get props => [
        id,
        requestType,
        requestTypeName,
        status,
        statusName,
        requestDetails,
        createdAt,
        updatedAt,
        startDate,
        endDate,
        daysRequested,
        loanAmount,
        monthlyRepaymentAmount,
        requestedTime,
        minutes,
        approvingManagerName,
        approvingHrName,
        rejectionReason,
        rejectedBy,
        attachmentUrl,
        attachmentFileName,
        employeeId,
        employeeName,
      ];
}

class PagedEmployeeRequests extends Equatable {
  const PagedEmployeeRequests({
    this.items = const [],
    this.pageNumber = 1,
    this.pageSize = 20,
    this.totalCount = 0,
    this.totalPages = 0,
    this.hasNextPage = false,
  });

  final List<EmployeeRequest> items;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasNextPage;

  @override
  List<Object?> get props => [
        items,
        pageNumber,
        pageSize,
        totalCount,
        totalPages,
        hasNextPage,
      ];
}
