import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_cubit.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lead_prefill.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<void> runCrmQuotationCreationFlow({
  required BuildContext context,
  required CrmCubit crmCubit,
  required Lead lead,
}) async {
  final l10n = AppLocalizations.of(context);
  final prefill = QuotationLeadPrefill(
    leadId: lead.id,
    customerId: lead.customerId,
    customerName: lead.displayCustomerName,
    leadName: lead.name,
    assignedUserId: lead.assignedUserId,
    associatedBy: lead.owner.trim().isNotEmpty ? lead.owner : null,
    estimatedAmount: lead.value > 0 ? lead.value : null,
  );

  final quotation = await showAddQuotationSheet(context, leadPrefill: prefill);
  if (!context.mounted || quotation == null) return;

  await crmCubit.linkLeadQuotation(
    leadId: lead.id,
    quotationNumber: quotation.number,
    value: quotation.amount,
  );

  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(l10n.crmQuotationLinked)));
}
