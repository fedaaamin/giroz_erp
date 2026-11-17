class RequestResponseModel {
  const RequestResponseModel({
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

  factory RequestResponseModel.fromJson(Map<String, dynamic> json) {
    int? asInt(Object? v) {
      if (v == null) return null;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString());
    }

    double? asDouble(Object? v) {
      if (v == null) return null;
      if (v is double) return v;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    DateTime? asDate(Object? v) {
      if (v == null) return null;
      return DateTime.tryParse(v.toString());
    }

    return RequestResponseModel(
      id: asInt(json['Id']),
      requestType: asInt(json['RequestType']),
      requestTypeName:
          (json['RequestTypeName'])?.toString(),
      status: asInt(json['Status']),
      statusName: (json['StatusName'])?.toString(),
      requestDetails:
          (json['RequestDetails'])?.toString(),
      createdAt: asDate(json['CreatedAt']),
      updatedAt: asDate(json['UpdatedAt']),
      startDate: asDate(json['StartDate']),
      endDate: asDate(json['EndDate']),
      daysRequested: asInt(json['DaysRequested']),
      loanAmount: asDouble(json['LoanAmount']),
      monthlyRepaymentAmount: asDouble(
        json['MonthlyRepaymentAmount'],
      ),
      requestedTime:
          (json['RequestedTime'])?.toString(),
      minutes: asInt(json['Minutes']),
      approvingManagerName: (json['ApprovingManagerName'])
          ?.toString(),
      approvingHrName:
          (json['ApprovingHrName'])?.toString(),
      rejectionReason:
          (json['RejectionReason'])?.toString(),
      rejectedBy: (json['RejectedBy'])?.toString(),
      attachmentUrl:
          (json['AttachmentUrl'])?.toString(),
      attachmentFileName: (json['AttachmentFileName'])
          ?.toString(),
      employeeId: json['EmployeeId']?.toString(),
      employeeName: json['EmployeeName']?.toString(),
    );
  }
}

class PagedRequestsModel {
  const PagedRequestsModel({
    this.items = const [],
    this.pageNumber = 1,
    this.pageSize = 20,
    this.totalCount = 0,
    this.totalPages = 0,
    this.hasNextPage = false,
  });

  final List<RequestResponseModel> items;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasNextPage;

  factory PagedRequestsModel.fromJson(Map<String, dynamic> json) {
    int asInt(Object? v) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? 0;
    }

    bool asBool(Object? v) {
      if (v is bool) return v;
      if (v is num) return v != 0;
      final text = v?.toString().trim().toLowerCase();
      return text == 'true' || text == '1';
    }

    final raw = json['Items'];
    final items = <RequestResponseModel>[];
    if (raw is List) {
      for (final e in raw) {
        if (e is Map) {
          items.add(
            RequestResponseModel.fromJson(Map<String, dynamic>.from(e)),
          );
        }
      }
    }

    final pageNumber = asInt(json['PageNumber'] ?? 1);
    final pageSize = asInt(json['PageSize'] ?? 20);
    final totalCount = asInt(json['TotalCount']);
    final totalPages = asInt(json['TotalPages']);
    final flagged = asBool(json['HasNextPage']);
    final hasNext = flagged ||
        (totalPages > 0 && pageNumber < totalPages) ||
        (totalCount > 0 && pageNumber * pageSize < totalCount) ||
        items.length >= pageSize;

    return PagedRequestsModel(
      items: items,
      pageNumber: pageNumber,
      pageSize: pageSize,
      totalCount: totalCount,
      totalPages: totalPages,
      hasNextPage: hasNext && items.isNotEmpty,
    );
  }
}

