class AttendanceTodayModel {
  const AttendanceTodayModel({
    this.id,
    this.date,
    this.signIn,
    this.signOut,
    this.signInStatus,
    this.signOutStatus,
    this.workingHours,
    this.workingHoursStatus,
    this.isWithinGeofence,
    this.checkInLocation,
    this.checkOutLocation,
    this.checkInLatitude,
    this.checkInLongitude,
    this.checkOutLatitude,
    this.checkOutLongitude,
  });

  final int? id;
  final String? date;
  final String? signIn;
  final String? signOut;
  final String? signInStatus;
  final String? signOutStatus;
  final String? workingHours;
  final String? workingHoursStatus;
  final bool? isWithinGeofence;
  final String? checkInLocation;
  final String? checkOutLocation;
  final double? checkInLatitude;
  final double? checkInLongitude;
  final double? checkOutLatitude;
  final double? checkOutLongitude;

  bool get isCheckedIn {
    final inn = _alive(signIn);
    if (!inn) return false;
    final out = _alive(signOut);
    return !out;
  }

  static bool _alive(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return false;
    final low = s.toLowerCase();
    return low != 'null' && low != '-' && low != '—';
  }

  factory AttendanceTodayModel.fromJson(Map<String, dynamic> json) {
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

    bool? asBool(Object? v) {
      if (v == null) return null;
      if (v is bool) return v;
      final s = v.toString().trim().toLowerCase();
      if (s == 'true' || s == '1') return true;
      if (s == 'false' || s == '0') return false;
      return null;
    }

    return AttendanceTodayModel(
      id: asInt(json['Id'] ?? json['id']),
      date: (json['Date'] ?? json['date'])?.toString(),
      signIn: (json['SignIn'] ?? json['signIn'])?.toString(),
      signOut: (json['SignOut'] ?? json['signOut'])?.toString(),
      signInStatus: (json['SignInStatus'] ?? json['signInStatus'])?.toString(),
      signOutStatus:
          (json['SignOutStatus'] ?? json['signOutStatus'])?.toString(),
      workingHours:
          (json['WorkingHours'] ?? json['workingHours'])?.toString(),
      workingHoursStatus: (json['WorkingHoursStatus'] ??
              json['workingHoursStatus'])
          ?.toString(),
      isWithinGeofence: asBool(
        json['IsWithinGeofence'] ?? json['isWithinGeofence'],
      ),
      checkInLocation:
          (json['CheckInLocation'] ?? json['checkInLocation'])?.toString(),
      checkOutLocation:
          (json['CheckOutLocation'] ?? json['checkOutLocation'])?.toString(),
      checkInLatitude:
          asDouble(json['CheckInLatitude'] ?? json['checkInLatitude']),
      checkInLongitude:
          asDouble(json['CheckInLongitude'] ?? json['checkInLongitude']),
      checkOutLatitude:
          asDouble(json['CheckOutLatitude'] ?? json['checkOutLatitude']),
      checkOutLongitude:
          asDouble(json['CheckOutLongitude'] ?? json['checkOutLongitude']),
    );
  }
}

class AttendanceSummaryModel {
  const AttendanceSummaryModel({
    this.totalDays = 0,
    this.presentDays = 0,
    this.absentDays = 0,
    this.lateDays = 0,
    this.earlyLeaveDays = 0,
    this.totalWorkingHours,
    this.averageWorkingHours,
  });

  final int totalDays;
  final int presentDays;
  final int absentDays;
  final int lateDays;
  final int earlyLeaveDays;
  final String? totalWorkingHours;
  final String? averageWorkingHours;

  factory AttendanceSummaryModel.fromJson(Map<String, dynamic> json) {
    int asInt(Object? v) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? 0;
    }

    return AttendanceSummaryModel(
      totalDays: asInt(json['TotalDays'] ?? json['totalDays']),
      presentDays: asInt(json['PresentDays'] ?? json['presentDays']),
      absentDays: asInt(json['AbsentDays'] ?? json['absentDays']),
      lateDays: asInt(json['LateDays'] ?? json['lateDays']),
      earlyLeaveDays: asInt(json['EarlyLeaveDays'] ?? json['earlyLeaveDays']),
      totalWorkingHours:
          (json['TotalWorkingHours'] ?? json['totalWorkingHours'])?.toString(),
      averageWorkingHours: (json['AverageWorkingHours'] ??
              json['averageWorkingHours'])
          ?.toString(),
    );
  }
}

class GeofenceStatusModel {
  const GeofenceStatusModel({
    required this.isWithinGeofence,
    this.distanceFromCenterMeters,
    this.officeLocation,
    this.message,
  });

  final bool isWithinGeofence;
  final double? distanceFromCenterMeters;
  final String? officeLocation;
  final String? message;

  factory GeofenceStatusModel.fromJson(Map<String, dynamic> json) {
    final distance = json['DistanceFromCenterMeters'] ??
        json['distanceFromCenterMeters'];
    return GeofenceStatusModel(
      isWithinGeofence:
          (json['IsWithinGeofence'] ?? json['isWithinGeofence'] ?? false)
              as bool,
      distanceFromCenterMeters: distance is num ? distance.toDouble() : null,
      officeLocation:
          (json['OfficeLocation'] ?? json['officeLocation'])?.toString(),
      message: (json['Message'] ?? json['message'])?.toString(),
    );
  }
}

class PagedAttendanceHistory {
  const PagedAttendanceHistory({
    this.items = const [],
    this.pageNumber = 1,
    this.pageSize = 20,
    this.totalCount = 0,
    this.totalPages = 0,
    this.hasNextPage = false,
  });

  final List<AttendanceTodayModel> items;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasNextPage;

  factory PagedAttendanceHistory.fromJson(Map<String, dynamic> json) {
    int asInt(Object? v) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? 0;
    }

    final rawItems = json['Items'] ?? json['items'];
    final items = <AttendanceTodayModel>[];
    if (rawItems is List) {
      for (final e in rawItems) {
        if (e is Map) {
          items.add(
            AttendanceTodayModel.fromJson(Map<String, dynamic>.from(e)),
          );
        }
      }
    }

    return PagedAttendanceHistory(
      items: items,
      pageNumber: asInt(json['PageNumber'] ?? json['pageNumber'] ?? 1),
      pageSize: asInt(json['PageSize'] ?? json['pageSize'] ?? 20),
      totalCount: asInt(json['TotalCount'] ?? json['totalCount']),
      totalPages: asInt(json['TotalPages'] ?? json['totalPages']),
      hasNextPage:
          (json['HasNextPage'] ?? json['hasNextPage'] ?? false) as bool,
    );
  }
}

class TeamAttendanceHistoryItem {
  const TeamAttendanceHistoryItem({
    this.id,
    this.employeeId,
    this.employeeName,
    this.departmentName,
    this.date,
    this.signIn,
    this.signOut,
    this.signInStatus,
    this.signOutStatus,
    this.workingHours,
    this.expectedHours,
    this.lateMinutes,
    this.isOnLeave,
    this.status,
  });

  final int? id;
  final String? employeeId;
  final String? employeeName;
  final String? departmentName;
  final String? date;
  final String? signIn;
  final String? signOut;
  final String? signInStatus;
  final String? signOutStatus;
  final String? workingHours;
  final String? expectedHours;
  final int? lateMinutes;
  final bool? isOnLeave;
  final String? status;

  factory TeamAttendanceHistoryItem.fromJson(Map<String, dynamic> json) {
    int? asInt(Object? v) {
      if (v == null) return null;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString());
    }

    bool? asBool(Object? v) {
      if (v == null) return null;
      if (v is bool) return v;
      final s = v.toString().trim().toLowerCase();
      if (s == 'true' || s == '1') return true;
      if (s == 'false' || s == '0') return false;
      return null;
    }

    return TeamAttendanceHistoryItem(
      id: asInt(json['Id'] ?? json['id']),
      employeeId: (json['EmployeeId'] ?? json['employeeId'])?.toString(),
      employeeName: (json['EmployeeName'] ?? json['employeeName'])?.toString(),
      departmentName:
          (json['DepartmentName'] ?? json['departmentName'])?.toString(),
      date: (json['Date'] ?? json['date'])?.toString(),
      signIn: (json['SignIn'] ?? json['signIn'])?.toString(),
      signOut: (json['SignOut'] ?? json['signOut'])?.toString(),
      signInStatus: (json['SignInStatus'] ?? json['signInStatus'])?.toString(),
      signOutStatus:
          (json['SignOutStatus'] ?? json['signOutStatus'])?.toString(),
      workingHours: (json['WorkingHours'] ??
              json['workingHours'] ??
              json['WorkedHours'] ??
              json['workedHours'])
          ?.toString(),
      expectedHours:
          (json['ExpectedHours'] ?? json['expectedHours'])?.toString(),
      lateMinutes: asInt(json['LateMinutes'] ?? json['lateMinutes']),
      isOnLeave: asBool(json['IsOnLeave'] ?? json['isOnLeave']),
      status: (json['Status'] ?? json['status'])?.toString(),
    );
  }
}

class PagedTeamAttendanceHistory {
  const PagedTeamAttendanceHistory({
    this.items = const [],
    this.pageNumber = 1,
    this.pageSize = 20,
    this.totalCount = 0,
    this.totalPages = 0,
    this.hasPreviousPage = false,
    this.hasNextPage = false,
  });

  final List<TeamAttendanceHistoryItem> items;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasPreviousPage;
  final bool hasNextPage;

  factory PagedTeamAttendanceHistory.fromJson(Map<String, dynamic> json) {
    int asInt(Object? v) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? 0;
    }

    bool asBool(Object? v) {
      if (v is bool) return v;
      final s = v?.toString().trim().toLowerCase();
      return s == 'true' || s == '1';
    }

    final rawItems = json['Items'] ?? json['items'];
    final items = <TeamAttendanceHistoryItem>[];
    if (rawItems is List) {
      for (final e in rawItems) {
        if (e is Map) {
          items.add(
            TeamAttendanceHistoryItem.fromJson(Map<String, dynamic>.from(e)),
          );
        }
      }
    }

    return PagedTeamAttendanceHistory(
      items: items,
      pageNumber: asInt(json['PageNumber'] ?? json['pageNumber'] ?? 1),
      pageSize: asInt(json['PageSize'] ?? json['pageSize'] ?? 20),
      totalCount: asInt(json['TotalCount'] ?? json['totalCount']),
      totalPages: asInt(json['TotalPages'] ?? json['totalPages']),
      hasPreviousPage:
          asBool(json['HasPreviousPage'] ?? json['hasPreviousPage']),
      hasNextPage: asBool(json['HasNextPage'] ?? json['hasNextPage']),
    );
  }
}

