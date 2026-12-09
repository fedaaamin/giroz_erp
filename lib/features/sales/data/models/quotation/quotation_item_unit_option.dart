import 'package:equatable/equatable.dart';

/// One UOM option for a quotation line item.
class QuotationItemUnitOption extends Equatable {
  const QuotationItemUnitOption({
    required this.id,
    required this.name,
    this.selected = false,
    this.refRatio = 1,
    this.isSmaller = false,
  });

  final String id;
  final String name;
  final bool selected;
  final double refRatio;
  final bool isSmaller;

  @override
  List<Object?> get props => [id, name, selected, refRatio, isSmaller];
}
