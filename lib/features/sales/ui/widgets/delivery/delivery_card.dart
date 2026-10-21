import 'package:flutter/material.dart';
import 'package:giroz_erp/core/helpers/date_formatter.dart';
import 'package:giroz_erp/features/sales/data/models/delivery.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/delivery_action_buttons.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/delivery_card_header.dart';
import 'package:giroz_erp/features/sales/ui/widgets/delivery/delivery_card_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/sales/logic/cubit/deliveries_cubit.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card_meta.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card_status.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class DeliveryCard extends StatelessWidget {
  const DeliveryCard({
    super.key,
    required this.delivery,
    this.onTap,
  });

  final Delivery delivery;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toString();
    final amount = NumberFormat('#,##0.00').format(delivery.totalAmount);
    final status = deliveryCardStatusStyle(
      isDark: isDark,
      severity: delivery.statusSeverity,
      label: delivery.status,
    );
    const radius = 20.0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(radius),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [scheme.surfaceContainerHigh, scheme.surface]
                : [Colors.white, const Color(0xFFF7FAFF)],
          ),
          border: Border.all(
            color: status.accent.withValues(alpha: isDark ? 0.35 : 0.18),
          ),
          boxShadow: [
            BoxShadow(
              color: status.accent.withValues(alpha: isDark ? 0.12 : 0.08),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 5,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        status.accent,
                        status.accent.withValues(alpha: 0.45),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: DeliveryCardHeader(delivery: delivery),
                            ),
                            const SizedBox(width: 8),
                            SalesOrderStatusPill(
                              style: status,
                              label: delivery.status,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? scheme.surfaceContainerHighest
                                    .withValues(alpha: 0.45)
                                : const Color(0xFFF1F5FB),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              SalesOrderMetaCell(
                                icon: Icons.calendar_today_outlined,
                                label: l10n.deliveryDate,
                                value: AppDateFormatter.short(
                                  delivery.deliveryDate,
                                  locale: locale,
                                ),
                              ),
                              SalesOrderMetaDivider(isDark: isDark),
                              Expanded(
                                child: SalesOrderMetaCell(
                                  icon: Icons.payments_outlined,
                                  label: l10n.totalAmount,
                                  value: amount,
                                  emphasize: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                        DeliveryActionButtons(
                          delivery: delivery,
                          cubit: context.read<DeliveriesCubit>(),
                          markDeliveredOnly: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
