class ProfilePersonalUpdate {
  const ProfilePersonalUpdate({
    required this.name,
    required this.address,
    required this.phoneNumber,
  });

  final String name;
  final String address;
  final String phoneNumber;

  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'Address': address,
      'PhoneNumber': phoneNumber,
    };
  }
}
