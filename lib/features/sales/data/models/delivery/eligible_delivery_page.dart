import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/eligible_delivery.dart';

class EligibleDeliveryPage extends Equatable {
  const EligibleDeliveryPage({
    required this.items,
    required this.pageNumber,
    required this.hasNextPage,
  });

  final List<EligibleDelivery> items;
  final int pageNumber;
  final bool hasNextPage;

  @override
  List<Object?> get props => [items, pageNumber, hasNextPage];
}
