class AttendanceTrackingPoint {
  const AttendanceTrackingPoint({
    required this.dayLabel,
    required this.dayNumber,
    required this.requiredCount,
    required this.attendance,
    required this.absence,
  });

  final String dayLabel;
  final int dayNumber;
  final int requiredCount;
  final int attendance;
  final int absence;

  factory AttendanceTrackingPoint.fromJson(Map<String, dynamic> json) {
    return AttendanceTrackingPoint(
      dayLabel: '${json['DayLabel'] ?? ''}',
      dayNumber: _asInt(json['DayNumber']),
      requiredCount: _asInt(json['Required']),
      attendance: _asInt(json['Attendance']),
      absence: _asInt(json['Absence']),
    );
  }
}

class AttendanceTrackingModel {
  const AttendanceTrackingModel({
    this.departmentId,
    this.departmentName,
    this.payrollId,
    this.payrollName,
    this.month = 0,
    this.year = 0,
    this.dataPoints = const [],
  });

  final int? departmentId;
  final String? departmentName;
  final int? payrollId;
  final String? payrollName;
  final int month;
  final int year;
  final List<AttendanceTrackingPoint> dataPoints;

  factory AttendanceTrackingModel.fromJson(Map<String, dynamic> json) {
    final rawPoints = json['DataPoints'];
    final points = <AttendanceTrackingPoint>[];
    if (rawPoints is List) {
      for (final item in rawPoints) {
        if (item is! Map) continue;
        points.add(
          AttendanceTrackingPoint.fromJson(Map<String, dynamic>.from(item)),
        );
      }
    }

    final departmentIdRaw = json['DepartmentId'];
    final payrollIdRaw = json['PayrollId'];
    return AttendanceTrackingModel(
      departmentId: departmentIdRaw == null ? null : _asInt(departmentIdRaw),
      departmentName: json['DepartmentName']?.toString(),
      payrollId: payrollIdRaw == null ? null : _asInt(payrollIdRaw),
      payrollName: json['PayrollName']?.toString(),
      month: _asInt(json['Month']),
      year: _asInt(json['Year']),
      dataPoints: points,
    );
  }
}

int _asInt(Object? value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}
