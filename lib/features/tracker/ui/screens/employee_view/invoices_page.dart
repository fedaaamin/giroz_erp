import 'package:giroz_erp/features/tracker/ui/helpers/tracker_master_lookup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/collection_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/invoice_result_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/settlement_page.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/stock/safe_detail_row.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_kpi_tile.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_section_title.dart';

class InvoicesPage extends StatefulWidget {
  const InvoicesPage({super.key});

  @override
  State<InvoicesPage> createState() => _InvoicesPageState();
}

class _InvoicesPageState extends State<InvoicesPage> {
  static const _invoicePreview = 3;
  bool _showAllInvoices = false;

  String _methodLabel(TrackerL10n l10n, PaymentMethod m) => switch (m) {
    PaymentMethod.cash => l10n.cash,
    PaymentMethod.cheque => l10n.cheque,
    PaymentMethod.bankTransfer => l10n.bankTransfer,
    PaymentMethod.onAccount => l10n.onAccount,
  };

  Future<void> _pickCustomerForCollection(
    BuildContext context, {
    required MasterData master,
    required TrackerL10n l10n,
    required bool isAr,
  }) async {
    final dueCustomers = [
      for (final c in master.customers)
        if (c.balance > 0.009) c,
    ]..sort((a, b) => b.balance.compareTo(a.balance));
    if (dueCustomers.isEmpty) {
      context.showError(l10n.noCustomersWithDue);
      return;
    }
    final maxH = MediaQuery.sizeOf(context).height * 0.55;
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      constraints: BoxConstraints(maxHeight: maxH),
      builder: (ctx) => SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.collectFromCustomer,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    l10n.collectFromCustomerHint,
                    style: TextStyle(
                      fontSize: 12,
                      color: TrackerColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: dueCustomers.length,
                itemBuilder: (_, i) {
                  final c = dueCustomers[i];
                  return ListTile(
                    dense: true,
                    leading: CircleAvatar(
                      backgroundColor: TrackerColors.info.withValues(
                        alpha: 0.15,
                      ),
                      child: const Icon(
                        Icons.person,
                        color: TrackerColors.info,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      c.label(isAr),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${l10n.balance}: ${Money.format(c.balance)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: TrackerColors.danger,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => Navigator.pop(ctx, c.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    TrackerNavigator.push(context, CollectionPage(customerId: picked));
  }

  Future<void> _openCollectionDetails(
    BuildContext context, {
    required CollectionEntry entry,
    required MasterData master,
    required TrackerL10n l10n,
    required bool isAr,
    required List<FieldDocument> invoices,
  }) async {
    Customer? customer;
    customer = master.customerOrNull(entry.customerId);
    final ledger = context.read<TrackerSessionCubit>().state.ledger;
    final inv = entry.invoiceId == null
        ? null
        : invoices.where((d) => d.uuid == entry.invoiceId).firstOrNull ??
              (ledger.invoices
                  .where((d) => d.uuid == entry.invoiceId)
                  .firstOrNull);
    final customerRemaining = customer?.balance ?? 0.0;
    final invoiceRemaining = entry.invoiceId != null
        ? ledger.collectableFor(entry.customerId, invoiceId: entry.invoiceId)
        : null;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.collectionDetails,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              TrackerCard(
                color: TrackerColors.successSoft,
                child: Column(
                  children: [
                    Text(
                      entry.receiptNo,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Money.format(entry.amount),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 26,
                        color: TrackerColors.success,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _methodLabel(l10n, entry.method),
                      style: TextStyle(color: TrackerColors.textMuted),
                    ),
                    const Divider(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                l10n.youCollected,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: TrackerColors.textMuted,
                                ),
                              ),
                              Text(
                                Money.format(entry.amount),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: TrackerColors.success,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                l10n.stillRemaining,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: TrackerColors.textMuted,
                                ),
                              ),
                              Text(
                                Money.format(
                                  invoiceRemaining ?? customerRemaining,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: TrackerColors.danger,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SafeDetailRow(
                label: l10n.customer,
                value: customer?.label(isAr) ?? entry.customerId,
              ),
              if (customer != null) ...[
                SafeDetailRow(
                  label: l10n.balance,
                  value: Money.format(customer.balance),
                ),
                SafeDetailRow(
                  label: l10n.stillRemaining,
                  value: Money.format(customerRemaining),
                ),
                if (customer.address.isNotEmpty)
                  SafeDetailRow(
                    label: l10n.addressLabel,
                    value: customer.address,
                  ),
              ],
              SafeDetailRow(
                label: l10n.taskDate,
                value: AppFormat.dateTime(entry.createdAt),
              ),
              SafeDetailRow(
                label: l10n.paymentMethod,
                value: _methodLabel(l10n, entry.method),
              ),
              if (inv != null) ...[
                SafeDetailRow(label: l10n.againstInvoice, value: inv.erpNumber),
                SafeDetailRow(
                  label: l10n.gross,
                  value: Money.format(inv.total),
                ),
                if (invoiceRemaining != null)
                  SafeDetailRow(
                    label: l10n.remainingOnInvoice,
                    value: Money.format(invoiceRemaining),
                  ),
              ] else
                SafeDetailRow(
                  label: l10n.againstInvoice,
                  value: l10n.noInvoiceOptional,
                ),
              if (entry.chequeId != null)
                SafeDetailRow(label: l10n.cheque, value: entry.chequeId!),
              if (entry.transferId != null)
                SafeDetailRow(
                  label: l10n.bankTransfer,
                  value: entry.transferId!,
                ),
              const SizedBox(height: 8),
              Text(
                l10n.collectionInSafe,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: TrackerColors.success,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final isAr = l10n.isAr;
    final session = context.watch<TrackerSessionCubit>().state;
    final master = session.master;
    final ledger = context.watch<TrackerSessionCubit>().state.ledger;
    if (master == null) return const Center(child: CircularProgressIndicator());

    final safe = ledger.safeBalance;
    final cashInvs = ledger.cashInvoices;
    final cashCols = ledger.cashCollections;
    final cashInvTotal = cashInvs.fold(0.0, (a, d) => a + d.total);
    final cashColTotal = cashCols.fold(0.0, (a, c) => a + c.amount);
    final invSorted = cashInvs.reversed.toList();
    final invVisible = _showAllInvoices
        ? invSorted
        : invSorted.take(_invoicePreview).toList();
    final hiddenInv = invSorted.length - invVisible.length;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TrackerCard(
            color: TrackerColors.successSoft,
            child: Column(
              children: [
                const Icon(
                  Icons.lock_outline,
                  color: TrackerColors.success,
                  size: 36,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.empSafe,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                Text(
                  Money.format(safe),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 28,
                    color: TrackerColors.success,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.safeFromInvoices,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: TrackerColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TrackerKpiTile(
                  label: l10n.safeCashCollections,
                  value: Money.format(cashColTotal),
                  icon: Icons.payments,
                  color: TrackerColors.info,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TrackerKpiTile(
                  label: l10n.safeCashInvoices,
                  value: Money.format(cashInvTotal),
                  icon: Icons.receipt_long,
                  color: TrackerColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Material(
            color: TrackerColors.success,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: () =>
                  TrackerNavigator.push(context, const SettlementPage()),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 18,
                  horizontal: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.event_available,
                      color: Colors.white,
                      size: 26,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      l10n.settlement,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _pickCustomerForCollection(
              context,
              master: master,
              l10n: l10n,
              isAr: isAr,
            ),
            icon: const Icon(Icons.payments_outlined),
            label: Text(
              l10n.collectFromCustomer,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              side: const BorderSide(color: TrackerColors.info),
              foregroundColor: TrackerColors.info,
            ),
          ),
          const SizedBox(height: 20),
          TrackerSectionTitle(l10n.safeCashCollections),
          if (cashCols.isEmpty)
            TrackerCard(
              child: Text(
                l10n.safeEmpty,
                style: TextStyle(color: TrackerColors.textMuted),
              ),
            )
          else
            for (final c in cashCols.reversed)
              Builder(
                builder: (_) {
                  String custName;
                  double remaining = 0;
                  final cust = master.customerOrNull(c.customerId);
                  custName = cust?.label(isAr) ?? c.customerId;
                  remaining = cust?.balance ?? 0;
                  if (c.invoiceId != null) {
                    remaining = ledger.collectableFor(
                      c.customerId,
                      invoiceId: c.invoiceId,
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TrackerCard(
                      onTap: () => _openCollectionDetails(
                        context,
                        entry: c,
                        master: master,
                        l10n: l10n,
                        isAr: isAr,
                        invoices: cashInvs,
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: TrackerColors.info.withValues(
                            alpha: 0.15,
                          ),
                          child: const Icon(
                            Icons.payments,
                            color: TrackerColors.info,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          c.receiptNo,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          '${_methodLabel(l10n, c.method)} · ${AppFormat.dateTime(c.createdAt)} · $custName\n${l10n.stillRemaining}: ${Money.format(remaining)}',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: TrackerColors.textMuted,
                          ),
                        ),
                        isThreeLine: true,
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              Money.format(c.amount),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: TrackerColors.success,
                              ),
                            ),
                            Text(
                              '${l10n.remaining}: ${Money.format(remaining)}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: TrackerColors.danger,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
          const SizedBox(height: 12),
          TrackerSectionTitle(
            l10n.latestInvoicesOnly,
            trailing: invSorted.length > _invoicePreview
                ? TextButton(
                    onPressed: () =>
                        setState(() => _showAllInvoices = !_showAllInvoices),
                    child: Text(
                      _showAllInvoices ? l10n.latestInvoicesOnly : l10n.viewAll,
                    ),
                  )
                : null,
          ),
          if (cashInvs.isEmpty)
            TrackerCard(
              child: Text(
                l10n.safeEmpty,
                style: TextStyle(color: TrackerColors.textMuted),
              ),
            )
          else ...[
            for (final inv in invVisible)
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
                      Icons.receipt_long,
                      color: TrackerColors.primary,
                    ),
                    title: Text(
                      inv.erpNumber,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      [
                        l10n.cashInvoice,
                        if (inv.salesOrderNumber != null) inv.salesOrderNumber!,
                      ].join(' · '),
                    ),
                    trailing: Text(
                      Money.format(inv.total),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: TrackerColors.success,
                      ),
                    ),
                  ),
                ),
              ),
            if (!_showAllInvoices && hiddenInv > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l10n.safeMoreInvoices(hiddenInv),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: TrackerColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
