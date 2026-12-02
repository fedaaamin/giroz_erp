import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/config/tracker_module_config.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/hist_tile.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/identity_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/invoice_tile.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/mini_fin.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/visit_header.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_accent_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomerDetailsPage extends StatelessWidget {
  const CustomerDetailsPage({super.key, required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final session = context.watch<TrackerSessionCubit>().state;
    final master = session.master;
    if (master == null) return const SizedBox.shrink();
    final c = master.customer(customerId);
    final isAr = l10n.isAr;
    final lastPay = c.visitHistory.where((h) => h.amount > 0).toList();
    final lastPayDate = lastPay.isNotEmpty ? lastPay.first.at : c.lastVisit;
    final mockInvs = [
      ...context.watch<TrackerSessionCubit>().state.ledger.invoices.where(
        (d) => d.customerId == c.id && !d.cancelled,
      ),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final locale = isAr ? 'ar' : 'en';
    final now = DateTime.now();
    final base = c.lastOrderAmount <= 0 ? 8000.0 : c.lastOrderAmount;
    final months = [
      (
        DateFormat('MMMM', locale).format(DateTime(now.year, now.month, 1)),
        base,
      ),
      (
        DateFormat('MMMM', locale).format(DateTime(now.year, now.month - 1, 1)),
        base * 0.86,
      ),
      (
        DateFormat('MMMM', locale).format(DateTime(now.year, now.month - 2, 1)),
        base * 1.26,
      ),
    ];
    final maxVol = months
        .map((e) => e.$2)
        .fold<double>(0, (a, b) => a > b ? a : b);
    final payTx = c.visitHistory.where((h) => h.amount > 0).toList();
    final txs = <(String, DateTime, double)>[
      if (mockInvs.isNotEmpty)
        for (final i in mockInvs.take(5)) (i.erpNumber, i.createdAt, i.total)
      else if (payTx.isNotEmpty)
        for (final h in payTx.take(5)) (h.outcome, h.at, h.amount)
      else
        for (var i = 0; i < c.lastInvoiceNos.take(5).length; i++)
          (
            c.lastInvoiceNos[i],
            (c.lastVisit ?? now).subtract(Duration(days: i * 14)),
            i < c.visitHistory.length
                ? c.visitHistory[i].amount
                : (c.lastOrderAmount * (1 - i * 0.15)).clamp(0, 999999),
          ),
    ];
    final visits = c.visitHistory.isNotEmpty
        ? c.visitHistory
        : [
            if (c.lastVisit != null)
              VisitHistoryItem(
                at: c.lastVisit!,
                outcome: l10n.done,
                amount: c.lastOrderAmount,
              ),
          ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            VisitHeader(
              title: l10n.salesPath,
              onProfile: () =>
                  TrackerNavigator.goToTab(context, TrackerTabId.more),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: [
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    child: Row(
                      children: [
                        Icon(
                          Icons.arrow_forward,
                          size: 18,
                          color: TrackerColors.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.backToPath,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: TrackerColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  IdentityCard(
                    name: c.label(isAr),
                    customerNo: '${l10n.customerNo}: ${c.id}',
                    address: c.address,
                    onMap: () => launchUrl(
                      Uri.parse(
                        'https://www.google.com/maps/dir/?api=1&destination=${c.lat},${c.lng}',
                      ),
                    ),
                    start: null,
                    call: () => launchUrl(Uri.parse('tel:${c.phone}')),
                    directions: () => launchUrl(
                      Uri.parse(
                        'https://www.google.com/maps/dir/?api=1&destination=${c.lat},${c.lng}',
                      ),
                    ),
                    l10n: l10n,
                  ),
                  const SizedBox(height: 16),
                  TrackerAccentCard(
                    accent: TrackerColors.danger,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.totalDebt,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: TrackerColors.textMuted,
                                  ),
                                ),
                                Text(
                                  Money.format(c.balance),
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: TrackerColors.danger,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: TrackerColors.dangerSoft,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.warning_amber_rounded,
                              color: TrackerColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: MiniFin(
                          l10n.creditLimit,
                          Money.format(c.creditLimit),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: MiniFin(
                          l10n.lastPayment,
                          lastPayDate == null
                              ? '—'
                              : AppFormat.date(lastPayDate),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TrackerCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.purchaseVolume,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: TrackerColors.primary,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.bar_chart,
                              color: TrackerColors.textMuted,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        for (final m in months) ...[
                          Row(
                            children: [
                              Text(
                                m.$1,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                Money.format(m.$2),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: maxVol == 0 ? 0 : m.$2 / maxVol,
                              minHeight: 8,
                              backgroundColor: TrackerColors.border,
                              color: TrackerColors.primary,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.latestInvoices,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: TrackerColors.primary,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => TrackerNavigator.goToTab(
                          context,
                          TrackerTabId.invoices,
                        ),
                        child: Text(
                          l10n.viewAll,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: TrackerColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  TrackerCard(
                    padding: EdgeInsets.zero,
                    child: mockInvs.isEmpty && c.lastInvoiceNos.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              '—',
                              style: TextStyle(color: TrackerColors.textMuted),
                            ),
                          )
                        : Column(
                            children: [
                              if (mockInvs.isNotEmpty)
                                for (
                                  var i = 0;
                                  i < mockInvs.take(3).length;
                                  i++
                                )
                                  InvoiceTile(
                                    no: mockInvs[i].erpNumber,
                                    date: AppFormat.date(mockInvs[i].createdAt),
                                    amount: mockInvs[i].total,
                                    paid: !mockInvs[i].cancelled,
                                    last: i == mockInvs.take(3).length - 1,
                                    l10n: l10n,
                                  )
                              else
                                for (
                                  var i = 0;
                                  i < c.lastInvoiceNos.take(3).length;
                                  i++
                                )
                                  InvoiceTile(
                                    no: c.lastInvoiceNos[i],
                                    date: AppFormat.date(
                                      (c.lastVisit ?? now).subtract(
                                        Duration(days: i * 14),
                                      ),
                                    ),
                                    amount: i < c.visitHistory.length
                                        ? c.visitHistory[i].amount
                                        : (c.lastOrderAmount * (1 - i * 0.15))
                                              .clamp(0, 999999),
                                    paid: i != 1,
                                    last:
                                        i ==
                                        c.lastInvoiceNos.take(3).length - 1,
                                    l10n: l10n,
                                  ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.txHistory,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: TrackerColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TrackerCard(
                    padding: EdgeInsets.zero,
                    child: txs.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              '—',
                              style: TextStyle(color: TrackerColors.textMuted),
                            ),
                          )
                        : Column(
                            children: [
                              for (var i = 0; i < txs.length; i++)
                                HistTile(
                                  icon: Icons.swap_horiz,
                                  title: txs[i].$1,
                                  date: AppFormat.date(txs[i].$2),
                                  amount: txs[i].$3,
                                  last: i == txs.length - 1,
                                ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.lastVisits,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: TrackerColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TrackerCard(
                    padding: EdgeInsets.zero,
                    child: visits.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              '—',
                              style: TextStyle(color: TrackerColors.textMuted),
                            ),
                          )
                        : Column(
                            children: [
                              for (var i = 0; i < visits.length; i++)
                                HistTile(
                                  icon: Icons.storefront,
                                  title: visits[i].outcome,
                                  date: AppFormat.date(visits[i].at),
                                  amount: visits[i].amount > 0
                                      ? visits[i].amount
                                      : null,
                                  last: i == visits.length - 1,
                                ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
