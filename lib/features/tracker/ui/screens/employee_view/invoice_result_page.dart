import 'package:giroz_erp/features/tracker/ui/helpers/tracker_master_lookup.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/documents/tracker_bluetooth_print_sheet.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_nested_scaffold.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/config/tracker_module_config.dart';
import 'package:giroz_erp/features/tracker/ui/documents/tracker_document_actions.dart';
import 'package:giroz_erp/features/tracker/ui/helpers/tracker_current_user.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/collection_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/replacement_page.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_invoice_lines_table.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_money_text.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_primary_button.dart';

class InvoiceResultPage extends StatelessWidget {
  const InvoiceResultPage({super.key, required this.document});

  final FieldDocument document;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final master = context.watch<TrackerSessionCubit>().state.master!;
    final customer = master.customerOrNull(document.customerId);
    if (customer == null) return const SizedBox.shrink();
    final isAr = l10n.isAr;
    return TrackerNestedScaffold(
      title: l10n.invoicePosted,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TrackerCard(
            color: TrackerColors.successSoft,
            child: Column(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: TrackerColors.success,
                  size: 56,
                ),
                const SizedBox(height: 8),
                Text(
                  document.erpNumber,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (document.salesOrderNumber != null)
                  Text(
                    '${l10n.salesOrderLabel} ${document.salesOrderNumber}',
                    style: TextStyle(color: TrackerColors.textMuted),
                  ),
                Text(
                  l10n.invoicePosted,
                  style: const TextStyle(
                    color: TrackerColors.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${l10n.printCount}: ${document.printCount}',
                  style: TextStyle(
                    fontSize: 12,
                    color: TrackerColors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                TrackerMoneyText(
                  document.total,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TrackerCard(
            child: TrackerInvoiceLinesTable(
              l10n: l10n,
              lines: document.lines,
              productLabel: (id) => master.productOrNull(id)?.label(isAr) ?? id,
            ),
          ),
          const SizedBox(height: 16),
          TrackerPrimaryButton(
            label: l10n.bluetoothPrint,
            icon: Icons.bluetooth,
            onPressed: () => TrackerBluetoothPrintSheet.show(context, document),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () =>
                TrackerDocumentActions.print(context, document, customer),
            icon: const Icon(Icons.print),
            label: Text(l10n.print),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => TrackerDocumentActions.shareWhatsApp(
              context,
              document,
              customer,
            ),
            icon: const Icon(Icons.chat),
            label: Text(l10n.shareWhatsapp),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () =>
                TrackerDocumentActions.sharePdf(context, document, customer),
            icon: const Icon(Icons.share),
            label: Text(l10n.sharePdf),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => TrackerNavigator.push(
              context,
              CollectionPage(invoice: document),
            ),
            icon: const Icon(Icons.payments_outlined),
            label: Text(l10n.collection),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () =>
                TrackerNavigator.push(context, const ReplacementPage()),
            icon: const Icon(Icons.swap_horiz),
            label: Text(l10n.replacement),
          ),
          if (TrackerCurrentUser.of(context)?.can('cancelInvoice') == true &&
              !document.cancelled) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () async {
                final cancelled = await context
                    .read<TrackerSessionCubit>()
                    .cancelInvoice(document.uuid, l10n.fieldCancelReason);
                if (cancelled == null || !context.mounted) return;
                context.showOk(l10n.cancelInvoice);
              },
              child: Text(
                l10n.cancelInvoice,
                style: const TextStyle(color: TrackerColors.danger),
              ),
            ),
          ],
          const SizedBox(height: 8),
          TextButton(
            onPressed: () =>
                TrackerNavigator.goToTab(context, TrackerTabId.route),
            child: Text(l10n.continueLabel),
          ),
        ],
      ),
    );
  }
}
