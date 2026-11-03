import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_form_lookups.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lookup_option.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_order_line_item.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_actions_row.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_sheet_handle.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/add_quotation_fields.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/add_quotation_items_section.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/add_quotation_notes_field.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/sheet/add_quotation_sheet_customer_hint.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/sheet/add_quotation_sheet_title.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/lookup/quotation_lookup_dropdown_result.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class AddQuotationSheetForm extends StatelessWidget {
  const AddQuotationSheetForm({
    super.key,
    required this.title,
    required this.onClose,
    required this.needsCustomer,
    required this.customerHint,
    required this.lookups,
    required this.startDate,
    required this.expiryDate,
    required this.currencyId,
    required this.customerId,
    required this.leadId,
    required this.salesId,
    required this.paymentTermId,
    required this.customers,
    required this.customersPageNumber,
    required this.customersHasNextPage,
    required this.loadCustomersPage,
    required this.leads,
    required this.salesUsers,
    required this.salesUsersPageNumber,
    required this.salesUsersHasNextPage,
    required this.loadSalesUsersPage,
    required this.lockLead,
    required this.showLead,
    required this.onPickStart,
    required this.onPickExpiry,
    required this.onCurrency,
    required this.onCustomerSelected,
    required this.onCreateCustomer,
    required this.onCustomersPageLoaded,
    required this.onLead,
    required this.onSalesUserSelected,
    required this.onSalesUsersPageLoaded,
    required this.onPaymentTerm,
    required this.items,
    required this.onAddItem,
    required this.onEditItem,
    required this.onDeleteItem,
    required this.notesController,
    required this.saving,
    required this.isEdit,
    required this.onSave,
    required this.onDiscard,
    this.refreshing = false,
  });

  final String title;
  final VoidCallback onClose;
  final bool needsCustomer;
  final String customerHint;
  final QuotationFormLookups? lookups;
  final bool refreshing;
  final DateTime startDate;
  final DateTime expiryDate;
  final String? currencyId;
  final String? customerId;
  final String? leadId;
  final String? salesId;
  final String? paymentTermId;
  final List<QuotationLookupOption> customers;
  final int customersPageNumber;
  final bool customersHasNextPage;
  final QuotationLookupPageLoader loadCustomersPage;
  final List<QuotationLookupOption> leads;
  final List<QuotationLookupOption> salesUsers;
  final int salesUsersPageNumber;
  final bool salesUsersHasNextPage;
  final QuotationLookupPageLoader loadSalesUsersPage;
  final bool lockLead;
  final bool showLead;
  final VoidCallback onPickStart;
  final VoidCallback onPickExpiry;
  final ValueChanged<String> onCurrency;
  final ValueChanged<QuotationLookupDropdownResult> onCustomerSelected;
  final VoidCallback onCreateCustomer;
  final ValueChanged<QuotationLookupDropdownResult> onCustomersPageLoaded;
  final ValueChanged<String?> onLead;
  final ValueChanged<QuotationLookupDropdownResult> onSalesUserSelected;
  final ValueChanged<QuotationLookupDropdownResult> onSalesUsersPageLoaded;
  final ValueChanged<String?> onPaymentTerm;
  final List<SalesOrderLineItem> items;
  final VoidCallback onAddItem;
  final ValueChanged<int> onEditItem;
  final ValueChanged<int> onDeleteItem;
  final TextEditingController notesController;
  final bool saving;
  final bool isEdit;
  final VoidCallback onSave;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lookups = this.lookups;
    final currencyLabel = _currencyLabel(lookups);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      children: [
        const SalesSheetHandle(),
        const SizedBox(height: 14),
        AddQuotationSheetTitle(title: title, onClose: onClose),
        if (refreshing) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(),
        ],
        const SizedBox(height: 12),
        if (needsCustomer && lookups == null)
          AddQuotationSheetCustomerHint(message: customerHint),
        if (lookups != null)
          AddQuotationFields(
            startDate: startDate,
            expiryDate: expiryDate,
            currencyId: currencyId,
            customerId: customerId,
            leadId: leadId,
            salesId: salesId,
            paymentTermId: paymentTermId,
            currencies: lookups.currencies,
            customers: customers,
            customersPageNumber: customersPageNumber,
            customersHasNextPage: customersHasNextPage,
            loadCustomersPage: loadCustomersPage,
            leads: leads,
            salesUsers: salesUsers,
            salesUsersPageNumber: salesUsersPageNumber,
            salesUsersHasNextPage: salesUsersHasNextPage,
            loadSalesUsersPage: loadSalesUsersPage,
            paymentTerms: lookups.paymentTerms,
            lockLead: lockLead,
            showLead: showLead,
            onPickStart: onPickStart,
            onPickExpiry: onPickExpiry,
            onCurrency: onCurrency,
            onCustomerSelected: onCustomerSelected,
            onCreateCustomer: onCreateCustomer,
            onCustomersPageLoaded: onCustomersPageLoaded,
            onLead: onLead,
            onSalesUserSelected: onSalesUserSelected,
            onSalesUsersPageLoaded: onSalesUsersPageLoaded,
            onPaymentTerm: onPaymentTerm,
          ),
        if (lookups != null) ...[
          const SizedBox(height: 20),
          Divider(
            color: Theme.of(
              context,
            ).colorScheme.outlineVariant.withValues(alpha: 0.35),
          ),
          const SizedBox(height: 12),
          AddQuotationItemsSection(
            items: items,
            currency: currencyLabel,
            onAdd: onAddItem,
            onEdit: onEditItem,
            onDelete: onDeleteItem,
          ),
          const SizedBox(height: 14),
          AddQuotationNotesField(controller: notesController),
          const SizedBox(height: 20),
          SalesActionsRow(
            primaryLabel: saving
                ? l10n.loading
                : (isEdit ? l10n.saveQuotation : l10n.save),
            secondaryLabel: l10n.discard,
            onPrimary: saving ? () {} : onSave,
            onSecondary: onDiscard,
          ),
        ],
      ],
    );
  }

  String _currencyLabel(QuotationFormLookups? lookups) {
    return lookups?.optionById(lookups.currencies, currencyId ?? '')?.name ??
        'EGP';
  }
}
