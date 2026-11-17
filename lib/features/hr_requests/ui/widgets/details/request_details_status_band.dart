import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/models/hr_request_card_vm.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class RequestDetailsStatusBand extends StatelessWidget {
  const RequestDetailsStatusBand({
    super.key,
    required this.status,
    required this.typeName,
    required this.requestId,
  });

  final HrRequestStatus status;
  final String typeName;
  final int? requestId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final accent = switch (status) {
      HrRequestStatus.pending => AppColors.accentAmber,
      HrRequestStatus.approved => AppColors.accentGreen,
      HrRequestStatus.rejected => AppColors.danger,
    };
    final statusLabel = switch (status) {
      HrRequestStatus.pending => l10n.pending,
      HrRequestStatus.approved => l10n.approved,
      HrRequestStatus.rejected => l10n.rejected,
    };

    return Container(
      // width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, topInset + 10, 20, 25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.secondary,
            Color.lerp(AppColors.secondaryBright, accent, 0.45)!,
          ],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  statusLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            typeName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.2,
              color: Colors.white,
            ),
          ),
          const SizedBox(
            height: 24,

          )

        ],
      ),
    );
  }
}
