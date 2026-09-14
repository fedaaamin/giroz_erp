class DashboardSummaryModel {
  const DashboardSummaryModel({
    this.pendingRequestsCount = 0,
    this.approvedRequestsCount = 0,
    this.remainingVacationDays = 0,
    this.lastAttendanceStatus,
    this.lastCheckIn,
    this.lastCheckOut,
    this.unreadNotificationsCount = 0,
    this.totalWorkedDays = 0,
    this.todayWorkingHours = 0,
    this.workingHoursCurrentMonth = 0,
    this.isCheckedIn = false,
  });

  final int pendingRequestsCount;
  final int approvedRequestsCount;
  final int remainingVacationDays;
  final String? lastAttendanceStatus;
  final DateTime? lastCheckIn;
  final DateTime? lastCheckOut;
  final int unreadNotificationsCount;
  final int totalWorkedDays;
  final double todayWorkingHours;
  final double workingHoursCurrentMonth;
  final bool isCheckedIn;

  DashboardSummaryModel copyWith({
    int? pendingRequestsCount,
    int? approvedRequestsCount,
    int? remainingVacationDays,
    String? lastAttendanceStatus,
    DateTime? lastCheckIn,
    DateTime? lastCheckOut,
    int? unreadNotificationsCount,
    int? totalWorkedDays,
    double? todayWorkingHours,
    double? workingHoursCurrentMonth,
    bool? isCheckedIn,
    bool clearLastAttendanceStatus = false,
    bool clearLastCheckIn = false,
    bool clearLastCheckOut = false,
  }) {
    return DashboardSummaryModel(
      pendingRequestsCount: pendingRequestsCount ?? this.pendingRequestsCount,
      approvedRequestsCount: approvedRequestsCount ?? this.approvedRequestsCount,
      remainingVacationDays: remainingVacationDays ?? this.remainingVacationDays,
      lastAttendanceStatus: clearLastAttendanceStatus
          ? null
          : (lastAttendanceStatus ?? this.lastAttendanceStatus),
      lastCheckIn: clearLastCheckIn ? null : (lastCheckIn ?? this.lastCheckIn),
      lastCheckOut:
          clearLastCheckOut ? null : (lastCheckOut ?? this.lastCheckOut),
      unreadNotificationsCount:
          unreadNotificationsCount ?? this.unreadNotificationsCount,
      totalWorkedDays: totalWorkedDays ?? this.totalWorkedDays,
      todayWorkingHours: todayWorkingHours ?? this.todayWorkingHours,
      workingHoursCurrentMonth:
          workingHoursCurrentMonth ?? this.workingHoursCurrentMonth,
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
    );
  }

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    int asInt(Object? v) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? 0;
    }

    double asDouble(Object? v) {
      if (v is double) return v;
      if (v is num) return v.toDouble();
      return double.tryParse(v?.toString() ?? '') ?? 0;
    }

    DateTime? asDate(Object? v) {
      if (v == null) return null;
      return DateTime.tryParse(v.toString());
    }

    return DashboardSummaryModel(
      pendingRequestsCount:
          asInt(json['PendingRequestsCount'] ?? json['pendingRequestsCount']),
      approvedRequestsCount:
          asInt(json['ApprovedRequestsCount'] ?? json['approvedRequestsCount']),
      remainingVacationDays:
          asInt(json['RemainingVacationDays'] ?? json['remainingVacationDays']),
      lastAttendanceStatus: (json['LastAttendanceStatus'] ??
              json['lastAttendanceStatus'])
          ?.toString(),
      lastCheckIn: asDate(json['LastCheckIn'] ?? json['lastCheckIn']),
      lastCheckOut: asDate(json['LastCheckOut'] ?? json['lastCheckOut']),
      unreadNotificationsCount: asInt(
        json['UnreadNotificationsCount'] ?? json['unreadNotificationsCount'],
      ),
      totalWorkedDays: asInt(json['TotalWorkedDays'] ?? json['totalWorkedDays']),
      todayWorkingHours:
          asDouble(json['TodayWorkingHours'] ?? json['todayWorkingHours']),
      workingHoursCurrentMonth: asDouble(
        json['WorkingHoursCurrentMonth'] ?? json['workingHoursCurrentMonth'],
      ),
      isCheckedIn: _asBool(json['IsCheckedIn'] ?? json['isCheckedIn']),
    );
  }
}

bool _asBool(Object? v) {
  if (v == true) return true;
  if (v == false || v == null) return false;
  final s = v.toString().trim().toLowerCase();
  return s == 'true' || s == '1' || s == 'yes';
}
