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
      id: asInt(json['Id'] ?? json['id']),
      requestType: asInt(json['RequestType'] ?? json['requestType']),
      requestTypeName:
          (json['RequestTypeName'] ?? json['requestTypeName'])?.toString(),
      status: asInt(json['Status'] ?? json['status']),
      statusName: (json['StatusName'] ?? json['statusName'])?.toString(),
      requestDetails:
          (json['RequestDetails'] ?? json['requestDetails'])?.toString(),
      createdAt: asDate(json['CreatedAt'] ?? json['createdAt']),
      updatedAt: asDate(json['UpdatedAt'] ?? json['updatedAt']),
      startDate: asDate(json['StartDate'] ?? json['startDate']),
      endDate: asDate(json['EndDate'] ?? json['endDate']),
      daysRequested: asInt(json['DaysRequested'] ?? json['daysRequested']),
      loanAmount: asDouble(json['LoanAmount'] ?? json['loanAmount']),
      monthlyRepaymentAmount: asDouble(
        json['MonthlyRepaymentAmount'] ?? json['monthlyRepaymentAmount'],
      ),
      requestedTime:
          (json['RequestedTime'] ?? json['requestedTime'])?.toString(),
      minutes: asInt(json['Minutes'] ?? json['minutes']),
      approvingManagerName: (json['ApprovingManagerName'] ??
              json['approvingManagerName'])
          ?.toString(),
      approvingHrName:
          (json['ApprovingHrName'] ?? json['approvingHrName'])?.toString(),
      rejectionReason:
          (json['RejectionReason'] ?? json['rejectionReason'])?.toString(),
      rejectedBy: (json['RejectedBy'] ?? json['rejectedBy'])?.toString(),
      attachmentUrl:
          (json['AttachmentUrl'] ?? json['attachmentUrl'])?.toString(),
      attachmentFileName: (json['AttachmentFileName'] ??
              json['attachmentFileName'])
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

    final raw = json['Items'] ?? json['items'];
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

    final pageNumber = asInt(json['PageNumber'] ?? json['pageNumber'] ?? 1);
    final pageSize = asInt(json['PageSize'] ?? json['pageSize'] ?? 20);
    final totalCount = asInt(json['TotalCount'] ?? json['totalCount']);
    final totalPages = asInt(json['TotalPages'] ?? json['totalPages']);
    final flagged = asBool(json['HasNextPage'] ?? json['hasNextPage']);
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

