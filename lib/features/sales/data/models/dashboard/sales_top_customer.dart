import 'package:equatable/equatable.dart';

class SalesTopCustomer extends Equatable {
  const SalesTopCustomer({
    required this.name,
    required this.amount,
    required this.tier,
    this.featured = false,
  });

  final String name;
  final double amount;
  final String tier;
  final bool featured;

  @override
  List<Object?> get props => [name, amount, tier, featured];
}
