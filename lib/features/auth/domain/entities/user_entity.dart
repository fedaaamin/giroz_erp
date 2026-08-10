import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.identifier,
    required this.companyId,
    required this.displayName,
  });

  final String id;
  final String identifier;
  final String companyId;
  final String displayName;

  @override
  List<Object?> get props => [id, identifier, companyId, displayName];
}
