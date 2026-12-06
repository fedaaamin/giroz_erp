import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/company_config/data/models/company_modules.dart';

/// Full `Data` payload from `/api/auth/company/configurations`.
class CompanyConfiguration extends Equatable {
  const CompanyConfiguration({
    this.companyId = '',
    this.companyName = '',
    this.companyDescription = '',
    this.companyCurrency = '',
    this.logoImageId = '',
    this.modules = const CompanyModules(),
  });

  final String companyId;
  final String companyName;
  final String companyDescription;
  final String companyCurrency;
  final String logoImageId;
  final CompanyModules modules;

  factory CompanyConfiguration.fromJson(Map<String, dynamic> json) {
    return CompanyConfiguration(
      companyId: jsonText(jsonAt(json, 'CompanyId')),
      companyName: jsonText(jsonAt(json, 'CompanyName')),
      companyDescription: jsonText(jsonAt(json, 'CompanyDescription')),
      companyCurrency: jsonText(jsonAt(json, 'CompanyCurrency')),
      logoImageId: jsonText(jsonAt(json, 'LogoImageId')),
      modules: CompanyModules.fromJson(json),
    );
  }

  @override
  List<Object?> get props => [
    companyId,
    companyName,
    companyDescription,
    companyCurrency,
    logoImageId,
    modules,
  ];
}
