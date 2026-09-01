import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_cubit.dart';
import 'package:giroz_erp/features/sales/domain/entities/quotation_lead_prefill.dart';
import 'package:giroz_erp/features/sales/presentation/cubits/quotations_cubit.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/quotation/add_quotation_sheet.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<void> runCrmQuotationCreationFlow({
  required BuildContext context,
  required CrmCubit crmCubit,
  required Lead lead,
}) async {
  final l10n = AppLocalizations.of(context);
  final prefill = QuotationLeadPrefill(
    leadId: lead.id,
    customerName: lead.company.trim().isNotEmpty ? lead.company : lead.name,
    leadName: lead.name,
    estimatedAmount: lead.value > 0 ? lead.value : null,
    associatedBy: lead.owner.trim().isNotEmpty ? lead.owner : null,
  );

  final quotation = await showAddQuotationSheet(
    context,
    leadPrefill: prefill,
  );
  if (!context.mounted || quotation == null) return;

  final quotationsCubit = sl<QuotationsCubit>();
  await quotationsCubit.add(quotation);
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
