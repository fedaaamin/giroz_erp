import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/claims/crm_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_lead_prefill.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/add_quotation/sheet/add_quotation_sheet.dart';

/// Opens create-quotation sheet. Returns created quotation, or null if cancelled.
Future<Quotation?> createCrmQuotationForLead({
  required BuildContext context,
  required LeadCard card,
}) async {
  final claims = context.read<ClaimsCubit>().state;
  if (!CrmClaimAccess.canCreateQuotation(claims)) return null;

  final prefill = QuotationLeadPrefill(
    leadId: card.id,
    customerId: card.customerId,
    customerName: card.displayCustomerName,
    leadName: card.title,
    assignedUserId: '',
    associatedBy: card.assignedUserName.trim().isNotEmpty
        ? card.assignedUserName
        : null,
    estimatedAmount: card.targetAmount > 0 ? card.targetAmount : null,
  );

  return showAddQuotationSheet(context, leadPrefill: prefill);
}
