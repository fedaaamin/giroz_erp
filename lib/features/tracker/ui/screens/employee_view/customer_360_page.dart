import 'package:giroz_erp/features/tracker/ui/helpers/tracker_master_lookup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/config/tracker_module_config.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/customer_details_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/visit_in_progress_page.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/fin_cell.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/quick_action.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/journey/visit_header.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_accent_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_primary_button.dart';
import 'package:url_launcher/url_launcher.dart';

class Customer360Page extends StatefulWidget {
  const Customer360Page({super.key, required this.customerId});

  final String customerId;

  @override
  State<Customer360Page> createState() => _Customer360PageState();
}

class _Customer360PageState extends State<Customer360Page> {
  final _reason = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _checkIn(Customer customer) async {
    setState(() => _busy = true);
    final reason = _reason.text.trim();
    final visit = await context.read<TrackerSessionCubit>().checkIn(
      customer,
      outsideReason: reason.isEmpty ? null : reason,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (visit == null) return;
    TrackerNavigator.push(
      context,
      VisitInProgressPage(customerId: customer.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final session = context.watch<TrackerSessionCubit>().state;
    final master = session.master;
    if (master == null) return const SizedBox.shrink();
    final c = master.customerOrNull(widget.customerId);
    if (c == null) return const SizedBox.shrink();
    final isAr = l10n.isAr;
    final visit = session.activeVisit;
    final openHere = visit != null && visit.customerId == c.id && visit.isOpen;
    final lastPay = c.visitHistory.where((h) => h.amount > 0).toList();
    final lastPayDate = lastPay.isNotEmpty ? lastPay.first.at : c.lastVisit;
    final usedPct = c.creditLimit <= 0
        ? 0.0
        : (c.balance / c.creditLimit).clamp(0.0, 1.0);
    final remaining = (c.creditLimit - c.balance).clamp(0, double.infinity);
    final promos = master.promotions
        .where((p) => c.promoIds.contains(p.id))
        .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            VisitHeader(
              title: l10n.appName,
              onProfile: () =>
                  TrackerNavigator.goToTab(context, TrackerTabId.more),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  InkWell(
                    onTap: () =>
                        TrackerNavigator.goToTab(context, TrackerTabId.route),
                    child: Row(
                      children: [
                        Icon(
                          Icons.arrow_forward,
                          size: 18,
                          color: TrackerColors.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.backToJourney,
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
                  TrackerAccentCard(
                    accent: TrackerColors.primary,
                    onTap: () => TrackerNavigator.push(
                      context,
                      CustomerDetailsPage(customerId: c.id),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.label(isAr),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: TrackerColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${l10n.customerNo}: ${c.id}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: TrackerColors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.place_outlined,
                                      size: 16,
                                      color: TrackerColors.textMuted,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        c.address,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: TrackerColors.textMuted,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_left,
                            color: TrackerColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: QuickAction(
                          icon: Icons.call,
                          label: l10n.call,
                          onTap: () => launchUrl(Uri.parse('tel:${c.phone}')),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: QuickAction(
                          icon: Icons.directions,
                          label: l10n.directions,
                          onTap: () => launchUrl(
                            Uri.parse(
                              'https://www.google.com/maps/dir/?api=1&destination=${c.lat},${c.lng}',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (openHere)
                    TrackerPrimaryButton(
                      label: l10n.continueVisit,
                      icon: Icons.play_circle,
                      onPressed: () => TrackerNavigator.push(
                        context,
                        VisitInProgressPage(customerId: c.id),
                      ),
                    )
                  else
                    TrackerPrimaryButton(
                      label: l10n.startVisit,
                      icon: Icons.play_circle,
                      loading: _busy,
                      onPressed: () => _checkIn(c),
                    ),
                  if (!openHere) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: _reason,
                      decoration: InputDecoration(
                        labelText: l10n.outsideReasonHint,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  TrackerAccentCard(
                    accent: TrackerColors.danger,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.financialSummary,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: TrackerColors.primary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: FinCell(
                                  l10n.indebtedness,
                                  Money.format(c.balance),
                                  TrackerColors.danger,
                                ),
                              ),
                              Expanded(
                                child: FinCell(
                                  l10n.creditLimit,
                                  Money.format(c.creditLimit),
                                  TrackerColors.text,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          FinCell(
                            l10n.lastPayment,
                            lastPayDate == null
                                ? '—'
                                : AppFormat.date(lastPayDate),
                            TrackerColors.text,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Text(
                                l10n.used,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: TrackerColors.textMuted,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                l10n.remaining,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: TrackerColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: usedPct,
                              minHeight: 8,
                              backgroundColor: TrackerColors.border,
                              color: TrackerColors.danger,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                Money.format(c.balance),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: TrackerColors.danger,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                Money.format(remaining),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TrackerAccentCard(
                    accent: TrackerColors.primary,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.promotions,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: TrackerColors.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (promos.isEmpty)
                            Text(
                              '—',
                              style: TextStyle(color: TrackerColors.textMuted),
                            )
                          else
                            for (final p in promos)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isAr ? p.title : p.titleEn,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      p.detail,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: TrackerColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                        ],
                      ),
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
