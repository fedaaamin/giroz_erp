import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/company_config/data/models/company_configuration.dart';
import 'package:giroz_erp/features/company_config/data/models/company_modules.dart';

enum CompanyConfigStatus { initial, loading, success, failure }

class CompanyConfigState extends Equatable {
  const CompanyConfigState({
    this.status = CompanyConfigStatus.initial,
    this.configuration = const CompanyConfiguration(),
  });

  final CompanyConfigStatus status;
  final CompanyConfiguration configuration;

  CompanyModules get modules => configuration.modules;

  CompanyConfigState copyWith({
    CompanyConfigStatus? status,
    CompanyConfiguration? configuration,
  }) {
    return CompanyConfigState(
      status: status ?? this.status,
      configuration: configuration ?? this.configuration,
    );
  }

  @override
  List<Object?> get props => [status, configuration];
}
