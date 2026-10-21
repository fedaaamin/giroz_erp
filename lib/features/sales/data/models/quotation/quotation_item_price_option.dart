import 'package:equatable/equatable.dart';

/// One visible price option for a quotation line item.
class QuotationItemPriceOption extends Equatable {
  const QuotationItemPriceOption({
    required this.key,
    required this.label,
    required this.amount,
  });

  final String key;
  final String label;
  final double amount;

  @override
  List<Object?> get props => [key, label, amount];
}
