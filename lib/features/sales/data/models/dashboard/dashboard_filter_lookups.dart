import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/dashboard_date_preset.dart';

class DashboardFilterLookups extends Equatable {
  const DashboardFilterLookups({
    this.users = const [],
    this.datePresets = const [],
    this.supportsCustomDateRange = false,
  });

  final List<QuotationLookupOption> users;
  final List<DashboardDatePreset> datePresets;
  final bool supportsCustomDateRange;

  factory DashboardFilterLookups.fromJson(Map<String, dynamic> json) {
    return DashboardFilterLookups(
      users: _users(json),
      datePresets: _datePresets(json),
      supportsCustomDateRange: jsonFlag(
        jsonAt(json, 'SupportsCustomDateRange'),
      ),
    );
  }

  @override
  List<Object?> get props => [users, datePresets, supportsCustomDateRange];
}

List<QuotationLookupOption> _users(Map<String, dynamic> json) {
  return [
    for (final row in jsonMaps(jsonAt(json, 'Users')))
      QuotationLookupOption.fromJson(row),
  ];
}

List<DashboardDatePreset> _datePresets(Map<String, dynamic> json) {
  return [
    for (final row in jsonMaps(jsonAt(json, 'DatePresets')))
      DashboardDatePreset.fromJson(row),
  ];
}
