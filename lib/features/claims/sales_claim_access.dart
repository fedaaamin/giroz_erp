import 'package:giroz_erp/core/constants/app_claims.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';

/// Claim checks for Sales module actions.
abstract final class SalesClaimAccess {
  // --- Quotations ---
  static bool canListQuotations(ClaimsState claims) => claims.allowsAll(const [
        GirozClaim.quotation,
        GirozClaim.quotationlist,
      ]);

  static bool canOpenQuotationForm(ClaimsState claims) =>
      claims.allows(GirozClaim.quotationform);

  static bool canEditQuotation(ClaimsState claims) =>
      claims.allows(GirozClaim.quotationEdit);

  static bool canDeleteQuotation(ClaimsState claims) =>
      claims.allows(GirozClaim.quotationDelete);

  static bool canConfirmQuotation(ClaimsState claims) =>
      claims.allows(GirozClaim.confirmQuotation);

  static bool canConvertQuotationToOrder(ClaimsState claims) =>
      claims.allows(GirozClaim.quotationCreateso);

  static bool canDownloadQuotationPdf(ClaimsState claims) =>
      claims.allows(GirozClaim.quotationPdf);

  static bool canChangeQuotationStatus(ClaimsState claims) =>
      claims.allows(GirozClaim.quotationStatus);

  static bool canViewAllQuotations(ClaimsState claims) =>
      claims.allows(GirozClaim.quotationViewall);

  static bool canUseQuotationOperations(ClaimsState claims) =>
      claims.allows(GirozClaim.quotationOperations);

  // --- Sales orders ---
  static bool canListOrders(ClaimsState claims) => claims.allowsAll(const [
        GirozClaim.salesorder,
        GirozClaim.salesorderlist,
      ]);

  static bool canOpenOrderForm(ClaimsState claims) =>
      claims.allows(GirozClaim.salesorderform);

  static bool canEditOrder(ClaimsState claims) =>
      claims.allows(GirozClaim.salesorderEdit);

  static bool canDeleteOrder(ClaimsState claims) =>
      claims.allows(GirozClaim.salesorderDelete);

  static bool canConfirmOrder(ClaimsState claims) =>
      claims.allows(GirozClaim.salesorderStatus);

  static bool canDownloadOrderPdf(ClaimsState claims) =>
      claims.allows(GirozClaim.salesorderPdf);

  static bool canCancelOrder(ClaimsState claims) =>
      claims.allows(GirozClaim.cancelSalesorder);

  static bool canCreateDeliveryFromOrder(ClaimsState claims) =>
      claims.allows(GirozClaim.salesorderCreatedelivery);

  static bool canViewAllOrders(ClaimsState claims) =>
      claims.allows(GirozClaim.salesorderViewall);

  // --- Deliveries ---
  static bool canListDeliveries(ClaimsState claims) => claims.allowsAll(const [
        GirozClaim.delivery,
        GirozClaim.deliverylist,
      ]);

  static bool canOpenDelivery(ClaimsState claims) =>
      claims.allows(GirozClaim.deliveryListViewAction);

  static bool canEditDelivery(ClaimsState claims) =>
      claims.allows(GirozClaim.deliveryEdit);

  static bool canDeleteDelivery(ClaimsState claims) =>
      claims.allows(GirozClaim.deliveryDelete);

  static bool canDownloadDeliveryPdf(ClaimsState claims) =>
      claims.allows(GirozClaim.deliveryPdf);

  static bool canChangeDeliveryStatus(ClaimsState claims) =>
      claims.allows(GirozClaim.deliveryStatus);

  static bool canUpdateDeliveryDate(ClaimsState claims) =>
      claims.allows(GirozClaim.updateDeliveryDate);

  static bool canViewAllDeliveries(ClaimsState claims) =>
      claims.allows(GirozClaim.deliveryViewall);

  static bool canOpenDeliveryForm(ClaimsState claims) =>
      claims.allows(GirozClaim.deliveryform);

  // --- Returns ---
  static bool canListReturns(ClaimsState claims) => claims.allowsAll(const [
        GirozClaim.salesreturn,
        GirozClaim.salesreturnlist,
      ]);

  static bool canOpenReturnForm(ClaimsState claims) =>
      claims.allows(GirozClaim.salesreturnform);

  static bool canEditReturn(ClaimsState claims) =>
      claims.allows(GirozClaim.salesreturnEdit);

  static bool canDeleteReturn(ClaimsState claims) =>
      claims.allows(GirozClaim.salesreturnDelete);

  static bool canDownloadReturnPdf(ClaimsState claims) =>
      claims.allows(GirozClaim.salesreturnPdf);

  static bool canChangeReturnStatus(ClaimsState claims) =>
      claims.allows(GirozClaim.salesreturnStatus);

  static bool canSaveReturn(ClaimsState claims) =>
      claims.allows(GirozClaim.savesalesreturnbutton);

  static bool canViewAllReturns(ClaimsState claims) =>
      claims.allows(GirozClaim.salesreturnViewall);

  static bool canUpdateReturnDate(ClaimsState claims) =>
      claims.allows(GirozClaim.updateSalesReturnDate);

  // --- Price visibility ---
  static bool canSeeUnitPrice(ClaimsState claims) =>
      claims.allows(GirozClaim.canSeeUnitPrice);

  static bool canSeeCostPrice(ClaimsState claims) =>
      claims.allows(GirozClaim.canSeeCostPrice);

  static bool canSeeSectoralPrice(ClaimsState claims) =>
      claims.allows(GirozClaim.canSeeSectoralPrice);

  static bool canSeePriceListPrice(ClaimsState claims) =>
      claims.allows(GirozClaim.canSeePriceListPrice);

  static bool canSeeAveragePrice(ClaimsState claims) =>
      claims.allows(GirozClaim.canSeeAveragePrice);

  static bool canSeeLastBuyingPrice(ClaimsState claims) =>
      claims.allows(GirozClaim.canSeeLastBuyingPrice);

  // --- Customers ---
  static bool canCreateCustomer(ClaimsState claims) =>
      claims.allows(GirozClaim.customerform);

  static bool canListCustomers(ClaimsState claims) => claims.allowsAll(const [
        GirozClaim.customer,
        GirozClaim.customerlist,
      ]);

  static bool canEditCustomer(ClaimsState claims) =>
      claims.allows(GirozClaim.customerEdit);

  static bool canExportCustomerPdf(ClaimsState claims) =>
      claims.allows(GirozClaim.customerPdfExport);

  static bool canManageCustomerCategory(ClaimsState claims) =>
      claims.allows(GirozClaim.customercategory);

  static bool canManageCustomerContacts(ClaimsState claims) =>
      claims.allowsAll(const [
        GirozClaim.customercontact,
        GirozClaim.customercontactlist,
      ]);

  static bool canOpenCustomerContactForm(ClaimsState claims) =>
      claims.allows(GirozClaim.customercontactform);

  static bool canSeeCustomerLedger(ClaimsState claims) =>
      claims.allows(GirozClaim.customerledger);

  static bool canSeeCustomerSpecialCreditLimit(ClaimsState claims) =>
      claims.allows(GirozClaim.customerSpecialCreditLimit);

  static bool canSeeCustomerSalesReport(ClaimsState claims) =>
      claims.allows(GirozClaim.customerSalesReport);
}
