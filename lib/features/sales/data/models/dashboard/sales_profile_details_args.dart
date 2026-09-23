import 'package:equatable/equatable.dart';

enum SalesProfileKind { customer, salesPerson, salesTeam }

class SalesProfileDetailsArgs extends Equatable {
  const SalesProfileDetailsArgs({
    required this.kind,
    required this.name,
    required this.amount,
    this.subtitle,
    this.rank,
  });

  final SalesProfileKind kind;
  final String name;
  final double amount;
  final String? subtitle;
  final int? rank;

  @override
  List<Object?> get props => [kind, name, amount, subtitle, rank];
}
