import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.role,
    required this.twoFactorEnabled,
  });

  final String id;
  final String displayName;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String role;
  final bool twoFactorEnabled;

  UserProfile copyWith({
    String? id,
    String? displayName,
    String? fullName,
    String? email,
    String? phone,
    String? address,
    String? role,
    bool? twoFactorEnabled,
  }) {
    return UserProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      role: role ?? this.role,
      twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
    );
  }

  @override
  List<Object?> get props => [
        id,
        displayName,
        fullName,
        email,
        phone,
        address,
        role,
        twoFactorEnabled,
      ];
}
