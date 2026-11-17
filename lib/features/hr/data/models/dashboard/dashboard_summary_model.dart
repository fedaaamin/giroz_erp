class DashboardBarPoint {
  const DashboardBarPoint({
    required this.date,
    required this.totalHours,
  });

  final DateTime? date;
  final double totalHours;

  factory DashboardBarPoint.fromJson(Map<String, dynamic> json) {
    return DashboardBarPoint(
      date: DateTime.tryParse('${json['Date'] ?? ''}'),
      totalHours: _asDouble(json['TotalHours']),
    );
  }
}

class DashboardPieChartData {
  const DashboardPieChartData({
    this.onTime = 0,
    this.late = 0,
    this.early = 0,
    this.overtime = 0,
  });

  final int onTime;
  final int late;
  final int early;
  final int overtime;

  int get total => onTime + late + early + overtime;

  factory DashboardPieChartData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const DashboardPieChartData();
    return DashboardPieChartData(
      onTime: _asInt(json['OnTime']),
      late: _asInt(json['Late']),
      early: _asInt(json['Early']),
      overtime: _asInt(json['Overtime']),
    );
  }
}

class DashboardSummaryModel {
  const DashboardSummaryModel({
    this.pendingRequestsCount = 0,
    this.approvedRequestsCount = 0,
    this.remainingVacationDays = 0,
    this.lastAttendanceStatus,
    this.lastCheckIn,
    this.lastCheckOut,
    this.unreadNotificationsCount = 0,
    this.currentMonthSalary,
    this.totalWorkedDays = 0,
    this.todayWorkingHours = 0,
    this.workingHoursCurrentWeek = 0,
    this.workingHoursCurrentMonth = 0,
    this.averageWorkingHoursPerMonth = 0,
    this.requiredDayWorkingHours = 0,
    this.requiredWeekWorkingHours = 0,
    this.requiredMonthWorkingHours = 0,
    this.isCheckedIn = false,
    this.barChartData = const [],
    this.pieChartData = const DashboardPieChartData(),
  });

  final int pendingRequestsCount;
  final int approvedRequestsCount;
  final int remainingVacationDays;
  final String? lastAttendanceStatus;
  final DateTime? lastCheckIn;
  final DateTime? lastCheckOut;
  final int unreadNotificationsCount;
  final double? currentMonthSalary;
  final int totalWorkedDays;
  final double todayWorkingHours;
  final double workingHoursCurrentWeek;
  final double workingHoursCurrentMonth;
  final double averageWorkingHoursPerMonth;
  final double requiredDayWorkingHours;
  final double requiredWeekWorkingHours;
  final double requiredMonthWorkingHours;
  final bool isCheckedIn;
  final List<DashboardBarPoint> barChartData;
  final DashboardPieChartData pieChartData;

  DashboardSummaryModel copyWith({
    int? pendingRequestsCount,
    int? approvedRequestsCount,
    int? remainingVacationDays,
    String? lastAttendanceStatus,
    DateTime? lastCheckIn,
    DateTime? lastCheckOut,
    int? unreadNotificationsCount,
    double? currentMonthSalary,
    int? totalWorkedDays,
    double? todayWorkingHours,
    double? workingHoursCurrentWeek,
    double? workingHoursCurrentMonth,
    double? averageWorkingHoursPerMonth,
    double? requiredDayWorkingHours,
    double? requiredWeekWorkingHours,
    double? requiredMonthWorkingHours,
    bool? isCheckedIn,
    List<DashboardBarPoint>? barChartData,
    DashboardPieChartData? pieChartData,
    bool clearLastAttendanceStatus = false,
    bool clearLastCheckIn = false,
    bool clearLastCheckOut = false,
    bool clearCurrentMonthSalary = false,
  }) {
    return DashboardSummaryModel(
      pendingRequestsCount: pendingRequestsCount ?? this.pendingRequestsCount,
      approvedRequestsCount:
          approvedRequestsCount ?? this.approvedRequestsCount,
      remainingVacationDays:
          remainingVacationDays ?? this.remainingVacationDays,
      lastAttendanceStatus: clearLastAttendanceStatus
          ? null
          : (lastAttendanceStatus ?? this.lastAttendanceStatus),
      lastCheckIn: clearLastCheckIn ? null : (lastCheckIn ?? this.lastCheckIn),
      lastCheckOut:
          clearLastCheckOut ? null : (lastCheckOut ?? this.lastCheckOut),
      unreadNotificationsCount:
          unreadNotificationsCount ?? this.unreadNotificationsCount,
      currentMonthSalary: clearCurrentMonthSalary
          ? null
          : (currentMonthSalary ?? this.currentMonthSalary),
      totalWorkedDays: totalWorkedDays ?? this.totalWorkedDays,
      todayWorkingHours: todayWorkingHours ?? this.todayWorkingHours,
      workingHoursCurrentWeek:
          workingHoursCurrentWeek ?? this.workingHoursCurrentWeek,
      workingHoursCurrentMonth:
          workingHoursCurrentMonth ?? this.workingHoursCurrentMonth,
      averageWorkingHoursPerMonth:
          averageWorkingHoursPerMonth ?? this.averageWorkingHoursPerMonth,
      requiredDayWorkingHours:
          requiredDayWorkingHours ?? this.requiredDayWorkingHours,
      requiredWeekWorkingHours:
          requiredWeekWorkingHours ?? this.requiredWeekWorkingHours,
      requiredMonthWorkingHours:
          requiredMonthWorkingHours ?? this.requiredMonthWorkingHours,
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
      barChartData: barChartData ?? this.barChartData,
      pieChartData: pieChartData ?? this.pieChartData,
    );
  }

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    final barRaw = json['BarChartData'];
    final bars = <DashboardBarPoint>[];
    if (barRaw is List) {
      for (final item in barRaw) {
        if (item is Map) {
          bars.add(
            DashboardBarPoint.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final pieRaw = json['PieChartData'];
    final pie = pieRaw is Map
        ? DashboardPieChartData.fromJson(Map<String, dynamic>.from(pieRaw))
        : const DashboardPieChartData();

    return DashboardSummaryModel(
      pendingRequestsCount: _asInt(json['PendingRequestsCount']),
      approvedRequestsCount: _asInt(json['ApprovedRequestsCount']),
      remainingVacationDays: _asInt(json['RemainingVacationDays']),
      lastAttendanceStatus: json['LastAttendanceStatus']?.toString(),
      lastCheckIn: DateTime.tryParse('${json['LastCheckIn'] ?? ''}'),
      lastCheckOut: DateTime.tryParse('${json['LastCheckOut'] ?? ''}'),
      unreadNotificationsCount: _asInt(json['UnreadNotificationsCount']),
      currentMonthSalary: json['CurrentMonthSalary'] == null
          ? null
          : _asDouble(json['CurrentMonthSalary']),
      totalWorkedDays: _asInt(json['TotalWorkedDays']),
      todayWorkingHours: _asDouble(json['TodayWorkingHours']),
      workingHoursCurrentWeek: _asDouble(json['WorkingHoursCurrentWeek']),
      workingHoursCurrentMonth: _asDouble(json['WorkingHoursCurrentMonth']),
      averageWorkingHoursPerMonth:
          _asDouble(json['AverageWorkingHoursPerMonth']),
      requiredDayWorkingHours: _asDouble(json['RequiredDayWorkingHours']),
      requiredWeekWorkingHours: _asDouble(json['RequiredWeekWorkingHours']),
      requiredMonthWorkingHours: _asDouble(json['RequiredMonthWorkingHours']),
      isCheckedIn: _asBool(json['IsCheckedIn']),
      barChartData: List.unmodifiable(bars),
      pieChartData: pie,
    );
  }
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _asDouble(Object? value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

bool _asBool(Object? value) {
  if (value == true) return true;
  if (value == false || value == null) return false;
  final text = value.toString().trim().toLowerCase();
  return text == 'true' || text == '1' || text == 'yes';
}
