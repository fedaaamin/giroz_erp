import 'package:equatable/equatable.dart';

/// One UOM option for a quotation line item.
class QuotationItemUnitOption extends Equatable {
  const QuotationItemUnitOption({
    required this.id,
    required this.name,
    this.selected = false,
    this.refRatio = 1,
  });

  final String id;
  final String name;
  final bool selected;
  final double refRatio;

  @override
  List<Object?> get props => [id, name, selected, refRatio];
}
