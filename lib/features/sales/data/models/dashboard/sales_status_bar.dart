import 'package:equatable/equatable.dart';

class SalesStatusBar extends Equatable {
  const SalesStatusBar({
    required this.id,
    required this.fraction,
    required this.colorValue,
    this.label = '',
    this.totalValue = 0,
  });

  /// confirmed | cancelled | draft | partially | fully
  final String id;
  final String label;
  final double fraction;
  final double totalValue;
  final int colorValue;

  @override
  List<Object?> get props => [id, label, fraction, totalValue, colorValue];
}
