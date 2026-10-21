import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/company_config/data/models/company_modules.dart';

enum CompanyConfigStatus { initial, loading, success, failure }

class CompanyConfigState extends Equatable {
  const CompanyConfigState({
    this.status = CompanyConfigStatus.initial,
    this.modules = const CompanyModules(),
  });

  final CompanyConfigStatus status;
  final CompanyModules modules;

  CompanyConfigState copyWith({
    CompanyConfigStatus? status,
    CompanyModules? modules,
  }) {
    return CompanyConfigState(
      status: status ?? this.status,
      modules: modules ?? this.modules,
    );
  }

  @override
  List<Object?> get props => [status, modules];
}
