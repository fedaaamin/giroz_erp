import 'package:equatable/equatable.dart';

class Customer extends Equatable {
  const Customer({
    required this.id,
    required this.name,
    required this.industry,
    required this.email,
    required this.phone,
    required this.status,
    required this.lifetimeValue,
  });

  final String id;
  final String name;
  final String industry;
  final String email;
  final String phone;
  final String status;
  final double lifetimeValue;

  Customer copyWith({
    String? id,
    String? name,
    String? industry,
    String? email,
    String? phone,
    String? status,
    double? lifetimeValue,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      industry: industry ?? this.industry,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      status: status ?? this.status,
      lifetimeValue: lifetimeValue ?? this.lifetimeValue,
    );
  }

  @override
  List<Object?> get props =>
      [id, name, industry, email, phone, status, lifetimeValue];
}
