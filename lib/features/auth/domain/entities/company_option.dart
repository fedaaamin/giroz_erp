 import 'package:equatable/equatable.dart';

/// One company from login `Companies` (`SelectListItem`).
class CompanyOption extends Equatable {
  const CompanyOption({
    required this.value,
    required this.text,
    this.selected = false,
  });

  final String value;
  final String text;
  final bool selected;

  factory CompanyOption.fromJson(Map<String, dynamic> json) {
    return CompanyOption(
      value: (json['Value'] ?? json['value'] ?? '').toString(),
      text: (json['Text'] ?? json['text'] ?? '').toString(),
      selected: json['Selected'] == true || json['selected'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'value': value,
        'text': text,
        'selected': selected,
      };

  @override
  List<Object?> get props => [value, text, selected];
}
