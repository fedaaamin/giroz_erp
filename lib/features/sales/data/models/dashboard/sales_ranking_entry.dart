import 'package:equatable/equatable.dart';

class SalesRankingEntry extends Equatable {
  const SalesRankingEntry({
    required this.rank,
    required this.name,
    required this.amount,
  });

  final int rank;
  final String name;
  final double amount;

  @override
  List<Object?> get props => [rank, name, amount];
}
