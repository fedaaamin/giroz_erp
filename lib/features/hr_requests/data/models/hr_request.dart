import 'package:equatable/equatable.dart';

enum HrRequestStatus { pending, approved, rejected }

enum HrRequestMetaKind { dateRange, amount, days, none }

class HrRequest extends Equatable {
  const HrRequest({
    required this.id,
    required this.code,
    required this.employeeName,
    required this.department,
    required this.type,
    required this.status,
    required this.description,
    this.statusName,
    this.metaKind = HrRequestMetaKind.none,
    this.metaLabel,
    this.requestedOn,
    this.italicNote = false,
    this.initials,
    this.managerName,
    this.hrName,
    this.daysRequested,
    this.startDate,
    this.endDate,
    this.hasAttachment = false,
    this.rejectionReason,
  });

  final String id;
  final String code;
  final String employeeName;
  final String department;
  final String type;
  final HrRequestStatus status;
  final String description;
  final String? statusName;
  final HrRequestMetaKind metaKind;
  final String? metaLabel;
  final String? requestedOn;
  final bool italicNote;
  final String? initials;
  final String? managerName;
  final String? hrName;
  final int? daysRequested;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool hasAttachment;
  final String? rejectionReason;

  @override
  List<Object?> get props => [
        id,
        code,
        employeeName,
        department,
        type,
        status,
        description,
        statusName,
        metaKind,
        metaLabel,
        requestedOn,
        italicNote,
        initials,
        managerName,
        hrName,
        daysRequested,
        startDate,
        endDate,
        hasAttachment,
        rejectionReason,
      ];
}
