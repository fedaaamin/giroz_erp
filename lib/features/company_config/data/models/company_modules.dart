import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

/// Company `Modules` flags that this app already uses.
class CompanyModules extends Equatable {
  const CompanyModules({
    this.haveCrm = true,
    this.hasSales = true,
    this.hasHr = true,
    this.hasTracker = true,
    this.hasTasks = true,
    this.campaignRequired = true,
    this.confirmQuotationInCrm = true,
    this.leadRequiredInQuotation = false,
    this.salesOrderPerItemDiscount = true,
    this.hasDefaultTaxForSales = false,
    this.defaultTaxForSalesId = '',
    this.itemDimensions = false,
    this.hasAdditionalColumn = false,
  });

  final bool haveCrm;
  final bool hasSales;
  final bool hasHr;
  final bool hasTracker;
  final bool hasTasks;
  final bool campaignRequired;
  final bool confirmQuotationInCrm;
  final bool leadRequiredInQuotation;
  final bool salesOrderPerItemDiscount;
  final bool hasDefaultTaxForSales;
  final String defaultTaxForSalesId;
  final bool itemDimensions;
  final bool hasAdditionalColumn;

  factory CompanyModules.fromJson(Map<String, dynamic> json) {
    final raw = jsonAt(json, 'Modules');
    final modules = raw is Map ? Map<String, dynamic>.from(raw) : json;
    return CompanyModules(
      haveCrm: jsonFlag(jsonAt(modules, 'HaveCRM')),
      hasSales: jsonFlag(jsonAt(modules, 'HasSales')),
      hasHr: jsonFlag(jsonAt(modules, 'HasHrModuel')),
      hasTracker: jsonAt(modules, 'HaveTracker') == null
          ? true
          : jsonFlag(jsonAt(modules, 'HaveTracker')),
      hasTasks: jsonFlag(jsonAt(modules, 'HaveTaskManagmentSystem')),
      campaignRequired: jsonFlag(jsonAt(modules, 'CampaignRequired')),
      confirmQuotationInCrm: jsonFlag(
        jsonAt(modules, 'HasConfirmQuotationColumnInCRM'),
      ),
      leadRequiredInQuotation: jsonFlag(
        jsonAt(modules, 'LeadRequiredInQuotation'),
      ),
      salesOrderPerItemDiscount: jsonFlag(
        jsonAt(modules, 'HasSalesOrderPerItemDiscount'),
      ),
      hasDefaultTaxForSales: jsonFlag(jsonAt(modules, 'HasDefaultTaxForSales')),
      defaultTaxForSalesId: jsonText(jsonAt(modules, 'DefaultTaxForSalesId')),
      itemDimensions: jsonFlag(jsonAt(modules, 'HasItemDimensions')),
      hasAdditionalColumn: jsonFlag(jsonAt(modules, 'HasAdditionalColumn')),
    );
  }

  /// Tax id to preselect when the company default is in [taxIds].
  String? matchingDefaultTaxId(Iterable<String> taxIds) {
    if (!hasDefaultTaxForSales) return null;
    final id = defaultTaxForSalesId.trim();
    if (id.isEmpty) return null;
    for (final taxId in taxIds) {
      if (taxId == id) return id;
    }
    return null;
  }

  @override
  List<Object?> get props => [
    haveCrm,
    hasSales,
    hasHr,
    hasTracker,
    hasTasks,
    campaignRequired,
    confirmQuotationInCrm,
    leadRequiredInQuotation,
    salesOrderPerItemDiscount,
    hasDefaultTaxForSales,
    defaultTaxForSalesId,
    itemDimensions,
    hasAdditionalColumn,
  ];
}
