import 'package:equatable/equatable.dart';

class RequestRejectReason extends Equatable {
  const RequestRejectReason({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;

  factory RequestRejectReason.fromJson(Map<String, dynamic> json) {
    return RequestRejectReason(
      id: (json['Id'] as num?)?.toInt() ?? 0,
      name: (json['Name'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [id, name];
}
