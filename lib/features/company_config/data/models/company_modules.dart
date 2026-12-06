import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

/// Company `Modules` flags from `/api/auth/company/configurations`.
class CompanyModules extends Equatable {
  const CompanyModules({
    this.id = 0,
    this.companyId = '',
    this.haveCrm = true,
    this.hasAccounting = false,
    this.reserveSalesOrderItems = false,
    this.createDeliveryWithShortage = false,
    this.allowPartialDelivery = false,
    this.requirePartialInvoicePaymentBeforeDelivery = false,
    this.validateDeliveryAmountAgainstInvoicePayment = false,
    this.allowPartialGoodsReceipt = false,
    this.inventoryTransactions = false,
    this.hasInventories = false,
    this.hasWorkOrder = false,
    this.hasManufacturing = false,
    this.hasPriceList = false,
    this.hasCarton = false,
    this.hasCartonRollsStorage = false,
    this.hasCartonRollItem = false,
    this.hasCartonRollPurchase = false,
    this.hasCartonRollSale = false,
    this.itemDimensions = false,
    this.hasItemColor = false,
    this.hasItemSize = false,
    this.hasBrand = false,
    this.hasRentModule = false,
    this.hasOffSet = false,
    this.hasMedicalCrm = false,
    this.getAllItems = false,
    this.getAllItemsForPurchase = false,
    this.quotationRequiredInSalesOrder = false,
    this.deleteInventoryItemsWhenEmpty = false,
    this.hasHr = true,
    this.hasMarketingModule = false,
    this.campaignRequired = true,
    this.hasSales = true,
    this.havePurchase = false,
    this.hasTasks = true,
    this.hasTracker = true,
    this.hasApprovalCycleForItem = false,
    this.hasConsignmentGoods = false,
    this.hasBankingConfirmation = false,
    this.hasStringBatchNumber = false,
    this.hasBatchNumberEntity = false,
    this.hasDeliveryCompany = false,
    this.salesOrderPerItemDiscount = false,
    this.confirmQuotationInCrm = true,
    this.hasAttendanceWithVisitsInCrm = false,
    this.hasChequeBook = false,
    this.hasBankIssued = false,
    this.hasFeedback = false,
    this.isIpscCompany = false,
    this.isGloricCompany = false,
    this.hasCustomerTaxNumberIsRequired = false,
    this.hasAllCustomerFieldsRequired = false,
    this.hasItemBrochureAndVideo = false,
    this.leadRequiredInQuotation = false,
    this.hasAdditionalColumn = false,
    this.additionalColumnDefaultName = '',
    this.hasDefaultTaxForSales = false,
    this.defaultTaxForSalesId = '',
    this.hasDefaultTaxForPurchase = false,
    this.defaultTaxForPurchaseId = '',
    this.hasCategoryUomBinding = false,
    this.hasItemRatio = false,
  });

  final int id;
  final String companyId;
  final bool haveCrm;
  final bool hasAccounting;
  final bool reserveSalesOrderItems;
  final bool createDeliveryWithShortage;
  final bool allowPartialDelivery;
  final bool requirePartialInvoicePaymentBeforeDelivery;
  final bool validateDeliveryAmountAgainstInvoicePayment;
  final bool allowPartialGoodsReceipt;
  final bool inventoryTransactions;
  final bool hasInventories;
  final bool hasWorkOrder;
  final bool hasManufacturing;
  final bool hasPriceList;
  final bool hasCarton;
  final bool hasCartonRollsStorage;
  final bool hasCartonRollItem;
  final bool hasCartonRollPurchase;
  final bool hasCartonRollSale;
  final bool itemDimensions;
  final bool hasItemColor;
  final bool hasItemSize;
  final bool hasBrand;
  final bool hasRentModule;
  final bool hasOffSet;
  final bool hasMedicalCrm;
  final bool getAllItems;
  final bool getAllItemsForPurchase;
  final bool quotationRequiredInSalesOrder;
  final bool deleteInventoryItemsWhenEmpty;
  final bool hasHr;
  final bool hasMarketingModule;
  final bool campaignRequired;
  final bool hasSales;
  final bool havePurchase;
  final bool hasTasks;
  final bool hasTracker;
  final bool hasApprovalCycleForItem;
  final bool hasConsignmentGoods;
  final bool hasBankingConfirmation;
  final bool hasStringBatchNumber;
  final bool hasBatchNumberEntity;
  final bool hasDeliveryCompany;
  final bool salesOrderPerItemDiscount;
  final bool confirmQuotationInCrm;
  final bool hasAttendanceWithVisitsInCrm;
  final bool hasChequeBook;
  final bool hasBankIssued;
  final bool hasFeedback;
  final bool isIpscCompany;
  final bool isGloricCompany;
  final bool hasCustomerTaxNumberIsRequired;
  final bool hasAllCustomerFieldsRequired;
  final bool hasItemBrochureAndVideo;
  final bool leadRequiredInQuotation;
  final bool hasAdditionalColumn;
  final String additionalColumnDefaultName;
  final bool hasDefaultTaxForSales;
  final String defaultTaxForSalesId;
  final bool hasDefaultTaxForPurchase;
  final String defaultTaxForPurchaseId;
  final bool hasCategoryUomBinding;
  final bool hasItemRatio;

  factory CompanyModules.fromJson(Map<String, dynamic> json) {
    final raw = jsonAt(json, 'Modules');
    final modules = raw is Map ? Map<String, dynamic>.from(raw) : json;
    return CompanyModules(
      id: jsonInt(jsonAt(modules, 'Id')),
      companyId: jsonText(jsonAt(modules, 'CompanyId')),
      haveCrm: jsonFlag(jsonAt(modules, 'HaveCRM')),
      hasAccounting: jsonFlag(jsonAt(modules, 'HasAccounting')),
      reserveSalesOrderItems: jsonFlag(
        jsonAt(modules, 'ReserveSalesOrderItems'),
      ),
      createDeliveryWithShortage: jsonFlag(
        jsonAt(modules, 'CreateDeliveryWithShortage'),
      ),
      allowPartialDelivery: jsonFlag(jsonAt(modules, 'AllowPartialDelivery')),
      requirePartialInvoicePaymentBeforeDelivery: jsonFlag(
        jsonAt(modules, 'RequirePartialInvoicePaymentBeforeDelivery'),
      ),
      validateDeliveryAmountAgainstInvoicePayment: jsonFlag(
        jsonAt(modules, 'ValidateDeliveryAmountAgainstInvoicePayment'),
      ),
      allowPartialGoodsReceipt: jsonFlag(
        jsonAt(modules, 'AllowPartialGoodsReceipt'),
      ),
      inventoryTransactions: jsonFlag(jsonAt(modules, 'InventoryTransactions')),
      hasInventories: jsonFlag(jsonAt(modules, 'HasInventories')),
      hasWorkOrder: jsonFlag(jsonAt(modules, 'HasWorkOrder')),
      hasManufacturing: jsonFlag(jsonAt(modules, 'HasManufacturing')),
      hasPriceList: jsonFlag(jsonAt(modules, 'HasPriceList')),
      hasCarton: jsonFlag(jsonAt(modules, 'HasCarton')),
      hasCartonRollsStorage: jsonFlag(jsonAt(modules, 'HasCartonRollsStorage')),
      hasCartonRollItem: jsonFlag(jsonAt(modules, 'HasCartonRollItem')),
      hasCartonRollPurchase: jsonFlag(jsonAt(modules, 'HasCartonRollPurchase')),
      hasCartonRollSale: jsonFlag(jsonAt(modules, 'HasCartonRollSale')),
      itemDimensions: jsonFlag(jsonAt(modules, 'HasItemDimensions')),
      hasItemColor: jsonFlag(jsonAt(modules, 'HasItemColor')),
      hasItemSize: jsonFlag(jsonAt(modules, 'HasItemSize')),
      hasBrand: jsonFlag(jsonAt(modules, 'HasBrand')),
      hasRentModule: jsonFlag(jsonAt(modules, 'HasRentModule')),
      hasOffSet: jsonFlag(jsonAt(modules, 'HasOffSet')),
      hasMedicalCrm: jsonFlag(jsonAt(modules, 'HasMedicalCRM')),
      getAllItems: jsonFlag(jsonAt(modules, 'GetAllItems')),
      getAllItemsForPurchase: jsonFlag(
        jsonAt(modules, 'GetAllItemsForPurchase'),
      ),
      quotationRequiredInSalesOrder: jsonFlag(
        jsonAt(modules, 'QuotationRequiredInSalesOrder'),
      ),
      deleteInventoryItemsWhenEmpty: jsonFlag(
        jsonAt(modules, 'DeleteInventoryItemsWhenEmpty'),
      ),
      hasHr: jsonFlag(jsonAt(modules, 'HasHrModuel')),
      hasMarketingModule: jsonFlag(jsonAt(modules, 'HasMarkentingModuel')),
      campaignRequired: jsonFlag(jsonAt(modules, 'CampaignRequired')),
      hasSales: jsonFlag(jsonAt(modules, 'HasSales')),
      havePurchase: jsonFlag(jsonAt(modules, 'HavePurchase')),
      hasTasks: jsonFlag(jsonAt(modules, 'HaveTaskManagmentSystem')),
      hasTracker: jsonAt(modules, 'HaveTracker') == null
          ? true
          : jsonFlag(jsonAt(modules, 'HaveTracker')),
      hasApprovalCycleForItem: jsonFlag(
        jsonAt(modules, 'HasApprovelCycleForItem'),
      ),
      hasConsignmentGoods: jsonFlag(jsonAt(modules, 'HasConsignmentGoods')),
      hasBankingConfirmation: jsonFlag(
        jsonAt(modules, 'HasBankingConfirmation'),
      ),
      hasStringBatchNumber: jsonFlag(jsonAt(modules, 'HasStringBatchNumber')),
      hasBatchNumberEntity: jsonFlag(jsonAt(modules, 'HasBatchNumberEntity')),
      hasDeliveryCompany: jsonFlag(jsonAt(modules, 'HasDeliveryCompany')),
      salesOrderPerItemDiscount: jsonFlag(
        jsonAt(modules, 'HasSalesOrderPerItemDiscount'),
      ),
      confirmQuotationInCrm: jsonFlag(
        jsonAt(modules, 'HasConfirmQuotationColumnInCRM'),
      ),
      hasAttendanceWithVisitsInCrm: jsonFlag(
        jsonAt(modules, 'HasAttendanceWithVisitsInCRM'),
      ),
      hasChequeBook: jsonFlag(jsonAt(modules, 'HasChequeBook')),
      hasBankIssued: jsonFlag(jsonAt(modules, 'HasBankIssued')),
      hasFeedback: jsonFlag(jsonAt(modules, 'HasFeedback')),
      isIpscCompany: jsonFlag(jsonAt(modules, 'IsIPSCCompany')),
      isGloricCompany: jsonFlag(jsonAt(modules, 'IsGloricCompany')),
      hasCustomerTaxNumberIsRequired: jsonFlag(
        jsonAt(modules, 'HasCustomerTaxNumberIsRequired'),
      ),
      hasAllCustomerFieldsRequired: jsonFlag(
        jsonAt(modules, 'HasAllCustomerFieldsRequired'),
      ),
      hasItemBrochureAndVideo: jsonFlag(
        jsonAt(modules, 'HasItemBrochureAndVideo'),
      ),
      leadRequiredInQuotation: jsonFlag(
        jsonAt(modules, 'LeadRequiredInQuotation'),
      ),
      hasAdditionalColumn: jsonFlag(jsonAt(modules, 'HasAdditionalColumn')),
      additionalColumnDefaultName: jsonText(
        jsonAt(modules, 'AdditionalColumnDefaultName'),
      ),
      hasDefaultTaxForSales: jsonFlag(
        jsonAt(modules, 'HasDefaultTaxForSales'),
      ),
      defaultTaxForSalesId: jsonText(jsonAt(modules, 'DefaultTaxForSalesId')),
      hasDefaultTaxForPurchase: jsonFlag(
        jsonAt(modules, 'HasDefaultTaxForPurchase'),
      ),
      defaultTaxForPurchaseId: jsonText(
        jsonAt(modules, 'DefaultTaxForPurchaseId'),
      ),
      hasCategoryUomBinding: jsonFlag(jsonAt(modules, 'HasCategoryUomBinding')),
      hasItemRatio: jsonFlag(jsonAt(modules, 'HasItemRatio')),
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
    id,
    companyId,
    haveCrm,
    hasAccounting,
    reserveSalesOrderItems,
    createDeliveryWithShortage,
    allowPartialDelivery,
    requirePartialInvoicePaymentBeforeDelivery,
    validateDeliveryAmountAgainstInvoicePayment,
    allowPartialGoodsReceipt,
    inventoryTransactions,
    hasInventories,
    hasWorkOrder,
    hasManufacturing,
    hasPriceList,
    hasCarton,
    hasCartonRollsStorage,
    hasCartonRollItem,
    hasCartonRollPurchase,
    hasCartonRollSale,
    itemDimensions,
    hasItemColor,
    hasItemSize,
    hasBrand,
    hasRentModule,
    hasOffSet,
    hasMedicalCrm,
    getAllItems,
    getAllItemsForPurchase,
    quotationRequiredInSalesOrder,
    deleteInventoryItemsWhenEmpty,
    hasHr,
    hasMarketingModule,
    campaignRequired,
    hasSales,
    havePurchase,
    hasTasks,
    hasTracker,
    hasApprovalCycleForItem,
    hasConsignmentGoods,
    hasBankingConfirmation,
    hasStringBatchNumber,
    hasBatchNumberEntity,
    hasDeliveryCompany,
    salesOrderPerItemDiscount,
    confirmQuotationInCrm,
    hasAttendanceWithVisitsInCrm,
    hasChequeBook,
    hasBankIssued,
    hasFeedback,
    isIpscCompany,
    isGloricCompany,
    hasCustomerTaxNumberIsRequired,
    hasAllCustomerFieldsRequired,
    hasItemBrochureAndVideo,
    leadRequiredInQuotation,
    hasAdditionalColumn,
    additionalColumnDefaultName,
    hasDefaultTaxForSales,
    defaultTaxForSalesId,
    hasDefaultTaxForPurchase,
    defaultTaxForPurchaseId,
    hasCategoryUomBinding,
    hasItemRatio,
  ];
}
