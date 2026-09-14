import 'package:equatable/equatable.dart';

class RequestStatusOption extends Equatable {
  const RequestStatusOption({required this.id, required this.name});

  final int id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}
