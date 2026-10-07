import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/claims/crm_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/sales/data/models/quotation.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_lead_prefill.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation_sheet.dart';

/// Opens create-quotation sheet. Returns created quotation, or null if cancelled.
Future<Quotation?> createCrmQuotationForLead({
  required BuildContext context,
  required Lead lead,
}) async {
  final claims = context.read<ClaimsCubit>().state;
  if (!CrmClaimAccess.canCreateQuotation(claims)) return null;

  final prefill = QuotationLeadPrefill(
    leadId: lead.id,
    customerId: lead.customerId,
    customerName: lead.displayCustomerName,
    leadName: lead.name,
    assignedUserId: lead.assignedUserId,
    associatedBy: lead.owner.trim().isNotEmpty ? lead.owner : null,
    estimatedAmount: lead.value > 0 ? lead.value : null,
  );

  return showAddQuotationSheet(context, leadPrefill: prefill);
}
