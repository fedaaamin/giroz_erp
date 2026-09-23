import 'package:equatable/equatable.dart';

class CrmNamedOption extends Equatable {
  const CrmNamedOption({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}
