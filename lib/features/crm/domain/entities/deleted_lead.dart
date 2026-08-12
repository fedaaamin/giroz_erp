import 'package:equatable/equatable.dart';

/// Soft-deleted CRM lead shown on the Deleted Leads tab.
class DeletedLead extends Equatable {
  const DeletedLead({
    required this.id,
    required this.name,
    required this.company,
    required this.code,
    required this.deletionReason,
    required this.deletedAt,
    required this.assignedTo,
    required this.value,
    this.currency = 'EGP',
    this.email = '',
    this.phone = '',
    this.source = 'Website',
  });

  final String id;
  final String name;
  final String company;
  final String code;
  final String deletionReason;
  final DateTime deletedAt;
  final String assignedTo;
  final double value;
  final String currency;
  final String email;
  final String phone;
  final String source;

  String get displayTitle =>
      company.trim().isNotEmpty ? company : name;

  DeletedLead copyWith({
    String? id,
    String? name,
    String? company,
    String? code,
    String? deletionReason,
    DateTime? deletedAt,
    String? assignedTo,
    double? value,
    String? currency,
    String? email,
    String? phone,
    String? source,
  }) {
    return DeletedLead(
      id: id ?? this.id,
      name: name ?? this.name,
      company: company ?? this.company,
      code: code ?? this.code,
      deletionReason: deletionReason ?? this.deletionReason,
      deletedAt: deletedAt ?? this.deletedAt,
      assignedTo: assignedTo ?? this.assignedTo,
      value: value ?? this.value,
      currency: currency ?? this.currency,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      source: source ?? this.source,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        company,
        code,
        deletionReason,
        deletedAt,
        assignedTo,
        value,
        currency,
        email,
        phone,
        source,
      ];
}
