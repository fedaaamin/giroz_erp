import 'package:equatable/equatable.dart';

class CreatedCustomer extends Equatable {
  const CreatedCustomer({
    required this.id,
    required this.name,
    this.paymentTermId = '',
    this.paymentTermName = '',
  });

  final String id;
  final String name;
  final String paymentTermId;
  final String paymentTermName;

  @override
  List<Object?> get props => [id, name, paymentTermId, paymentTermName];
}
