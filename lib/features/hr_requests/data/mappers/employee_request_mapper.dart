import 'package:giroz_erp/features/hr/data/models/request/request_models.dart';
import 'package:giroz_erp/features/hr/data/models/request/request_type_models.dart'
    as dto;
import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/models/request_type_info.dart';

abstract final class EmployeeRequestMapper {
  static EmployeeRequest fromModel(RequestResponseModel m) {
    return EmployeeRequest(
      id: m.id,
      requestType: m.requestType,
      requestTypeName: m.requestTypeName,
      status: m.status,
      statusName: m.statusName,
      requestDetails: m.requestDetails,
      createdAt: m.createdAt,
      updatedAt: m.updatedAt,
      startDate: m.startDate,
      endDate: m.endDate,
      daysRequested: m.daysRequested,
      loanAmount: m.loanAmount,
      monthlyRepaymentAmount: m.monthlyRepaymentAmount,
      requestedTime: m.requestedTime,
      minutes: m.minutes,
      approvingManagerName: m.approvingManagerName,
      approvingHrName: m.approvingHrName,
      rejectionReason: m.rejectionReason,
      rejectedBy: m.rejectedBy,
      attachmentUrl: m.attachmentUrl,
      attachmentFileName: m.attachmentFileName,
      employeeId: m.employeeId,
      employeeName: m.employeeName,
    );
  }

  static PagedEmployeeRequests fromPaged(PagedRequestsModel m) {
    return PagedEmployeeRequests(
      items: m.items.map(fromModel).toList(),
      pageNumber: m.pageNumber,
      pageSize: m.pageSize,
      totalCount: m.totalCount,
      totalPages: m.totalPages,
      hasNextPage: m.hasNextPage,
    );
  }

  static RequestTypeInfo fromTypeModel(dto.RequestTypeInfoModel m) {
    return RequestTypeInfo(
      id: m.id,
      name: m.name,
      description: m.description,
      fields: m.fields.map(_fromFieldModel).toList(),
      requiresDateRange: m.requiresDateRange,
      requiresAmount: m.requiresAmount,
      requiresTime: m.requiresTime,
    );
  }

  static RequestTypeField _fromFieldModel(dto.RequestTypeFieldModel m) {
    return RequestTypeField(
      fieldName: m.fieldName,
      propertyName: m.propertyName,
      dataType: switch (m.dataType) {
        dto.RequestFieldDataType.text => RequestFieldDataType.text,
        dto.RequestFieldDataType.date => RequestFieldDataType.date,
        dto.RequestFieldDataType.number => RequestFieldDataType.number,
        dto.RequestFieldDataType.file => RequestFieldDataType.file,
        dto.RequestFieldDataType.unknown => RequestFieldDataType.unknown,
      },
      isVisible: m.isVisible,
      isRequired: m.isRequired,
      minValue: m.minValue,
      maxValue: m.maxValue,
      pattern: m.pattern,
    );
  }
}
