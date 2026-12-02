import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_nested_scaffold.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/documents/tracker_document_actions.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/invoice_result_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/settlement_page.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_kpi_tile.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_primary_button.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_section_title.dart';

class DayOverviewPage extends StatelessWidget {
  const DayOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final session = context.watch<TrackerSessionCubit>().state;
    final ledger = context.watch<TrackerSessionCubit>().state.ledger;
    final master = session.master;
    final shift = session.shift;
    if (master == null || shift == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final done = master.journey
        .where((s) => s.status == VisitStatus.completed)
        .length;
    return TrackerNestedScaffold(
      title: l10n.day,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: TrackerKpiTile(
                  soft: false,
                  label: l10n.visits,
                  value: '$done/${master.journey.length}',
                  icon: Icons.storefront_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TrackerKpiTile(
                  soft: false,
                  label: l10n.empSafe,
                  value: Money.format(shift.cashInHand),
                  icon: Icons.lock_outline_rounded,
                  color: TrackerColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TrackerKpiTile(
                  soft: false,
                  label: l10n.invoices,
                  value:
                      '${ledger.invoices.where((i) => !i.cancelled).length}',
                  icon: Icons.receipt_long_rounded,
                  color: TrackerColors.accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TrackerKpiTile(
                  soft: false,
                  label: l10n.collections,
                  value: '${ledger.collections.length}',
                  icon: Icons.account_balance_wallet_rounded,
                  color: TrackerColors.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TrackerPrimaryButton(
            label: l10n.settlement,
            icon: Icons.event_available,
            onPressed: () =>
                TrackerNavigator.push(context, const SettlementPage()),
          ),
          if (ledger.invoices.isNotEmpty) ...[
            const SizedBox(height: 16),
            TrackerSectionTitle(l10n.invoices),
            for (final inv in ledger.invoices.reversed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TrackerCard(
                  onTap: () => TrackerNavigator.push(
                    context,
                    InvoiceResultPage(document: inv),
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      inv.cancelled
                          ? Icons.cancel_outlined
                          : Icons.receipt_long,
                      color: inv.cancelled
                          ? TrackerColors.danger
                          : TrackerColors.primary,
                    ),
                    title: Text(
                      inv.erpNumber,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      [
                        if (inv.salesOrderNumber != null) inv.salesOrderNumber!,
                        '${l10n.printCount} ${inv.printCount}',
                        if (inv.cancelled) l10n.cancelInvoice,
                      ].join(' · '),
                    ),
                    trailing: inv.cancelled
                        ? null
                        : IconButton(
                            tooltip: l10n.reprint,
                            onPressed: () => TrackerDocumentActions.print(
                              context,
                              inv,
                              master.customer(inv.customerId),
                            ),
                            icon: const Icon(Icons.print_outlined),
                          ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
