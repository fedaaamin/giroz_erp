class CreateCustomerDraft {
  const CreateCustomerDraft({
    required this.name,
    required this.representativeName,
    required this.paymentTermId,
    required this.paymentMethodId,
    required this.countryId,
    required this.governmentId,
    required this.phoneNumber,
    required this.address,
  });

  final String name;
  final String representativeName;
  final String paymentTermId;
  final String paymentMethodId;
  final String countryId;
  final String governmentId;
  final String phoneNumber;
  final String address;

  Map<String, dynamic> toJson() {
    return {
      'Name': name.trim(),
      'PhoneNumber': phoneNumber.trim(),
      'CountryId': _wholeNumber(countryId),
      'StateId': _wholeNumber(governmentId),
      'Address': address.trim(),
      'PaymentTermId': _emptyToNull(paymentTermId),
    };
  }
}

int? _wholeNumber(String value) => int.tryParse(value.trim());

String? _emptyToNull(String value) {
  final text = value.trim();
  if (text.isEmpty) return null;
  return text;
}
