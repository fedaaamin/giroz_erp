import 'package:equatable/equatable.dart';

enum HrRequestStatus { pending, approved, rejected }

enum HrRequestMetaKind { dateRange, amount, none }

class HrRequest extends Equatable {
  const HrRequest({
    required this.id,
    required this.code,
    required this.employeeName,
    required this.department,
    required this.type,
    required this.status,
    required this.description,
    this.metaKind = HrRequestMetaKind.none,
    this.metaLabel,
    this.requestedOn,
    this.italicNote = false,
    this.initials,
  });

  final String id;
  final String code;
  final String employeeName;
  final String department;
  final String type;
  final HrRequestStatus status;
  final String description;
  final HrRequestMetaKind metaKind;
  final String? metaLabel;
  final String? requestedOn;
  final bool italicNote;
  final String? initials;

  @override
  List<Object?> get props => [
        id,
        code,
        employeeName,
        department,
        type,
        status,
        description,
        metaKind,
        metaLabel,
        requestedOn,
        italicNote,
        initials,
      ];
}
