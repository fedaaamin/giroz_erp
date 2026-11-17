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
      id: asInt(json['Id']),
      date: (json['Date'])?.toString(),
      signIn: (json['SignIn'])?.toString(),
      signOut: (json['SignOut'])?.toString(),
      signInStatus: (json['SignInStatus'])?.toString(),
      signOutStatus:
          (json['SignOutStatus'])?.toString(),
      workingHours:
          (json['WorkingHours'])?.toString(),
      workingHoursStatus: (json['WorkingHoursStatus'])
          ?.toString(),
      isWithinGeofence: asBool(
        json['IsWithinGeofence'],
      ),
      checkInLocation:
          (json['CheckInLocation'])?.toString(),
      checkOutLocation:
          (json['CheckOutLocation'])?.toString(),
      checkInLatitude:
          asDouble(json['CheckInLatitude']),
      checkInLongitude:
          asDouble(json['CheckInLongitude']),
      checkOutLatitude:
          asDouble(json['CheckOutLatitude']),
      checkOutLongitude:
          asDouble(json['CheckOutLongitude']),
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
      totalDays: asInt(json['TotalDays']),
      presentDays: asInt(json['PresentDays']),
      absentDays: asInt(json['AbsentDays']),
      lateDays: asInt(json['LateDays']),
      earlyLeaveDays: asInt(json['EarlyLeaveDays']),
      totalWorkingHours:
          (json['TotalWorkingHours'])?.toString(),
      averageWorkingHours: (json['AverageWorkingHours'])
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
    final distance = json['DistanceFromCenterMeters'];
    return GeofenceStatusModel(
      isWithinGeofence:
          (json['IsWithinGeofence'] ?? false)
              as bool,
      distanceFromCenterMeters: distance is num ? distance.toDouble() : null,
      officeLocation:
          (json['OfficeLocation'])?.toString(),
      message: (json['Message'])?.toString(),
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

    final rawItems = json['Items'];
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
      pageNumber: asInt(json['PageNumber'] ?? 1),
      pageSize: asInt(json['PageSize'] ?? 20),
      totalCount: asInt(json['TotalCount']),
      totalPages: asInt(json['TotalPages']),
      hasNextPage:
          (json['HasNextPage'] ?? false) as bool,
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
      id: asInt(json['Id']),
      employeeId: (json['EmployeeId'])?.toString(),
      employeeName: (json['EmployeeName'])?.toString(),
      departmentName:
          (json['DepartmentName'])?.toString(),
      date: (json['Date'])?.toString(),
      signIn: (json['SignIn'])?.toString(),
      signOut: (json['SignOut'])?.toString(),
      signInStatus: (json['SignInStatus'])?.toString(),
      signOutStatus:
          (json['SignOutStatus'])?.toString(),
      workingHours: (json['WorkingHours'])
          ?.toString(),
      expectedHours:
          (json['ExpectedHours'])?.toString(),
      lateMinutes: asInt(json['LateMinutes']),
      isOnLeave: asBool(json['IsOnLeave']),
      status: (json['Status'])?.toString(),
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

    final rawItems = json['Items'];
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
      pageNumber: asInt(json['PageNumber'] ?? 1),
      pageSize: asInt(json['PageSize'] ?? 20),
      totalCount: asInt(json['TotalCount']),
      totalPages: asInt(json['TotalPages']),
      hasPreviousPage:
          asBool(json['HasPreviousPage']),
      hasNextPage: asBool(json['HasNextPage']),
    );
  }
}

