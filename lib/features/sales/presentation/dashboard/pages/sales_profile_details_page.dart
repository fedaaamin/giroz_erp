import 'package:flutter/material.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/presentation/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/domain/entities/dashboard/sales_profile_details_args.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

void openSalesProfileDetails(
  BuildContext context,
  SalesProfileDetailsArgs args,
) {
  Navigator.of(context).push(
    AppPageRoute<void>(
      builder: (_) => SalesProfileDetailsPage(args: args),
    ),
  );
}

class SalesProfileDetailsPage extends StatelessWidget {
  const SalesProfileDetailsPage({
    super.key,
    required this.args,
    this.onHome,
  });

  final SalesProfileDetailsArgs args;
  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final money = NumberFormat.currency(locale: 'en_US', symbol: '\$');
    final initial =
        args.name.trim().isNotEmpty ? args.name.trim()[0].toUpperCase() : '?';

    final title = switch (args.kind) {
      SalesProfileKind.customer => l10n.salesCustomerDetails,
      SalesProfileKind.salesPerson => l10n.salesPersonDetails,
      SalesProfileKind.salesTeam => l10n.salesTeamDetails,
    };

    final typeLabel = switch (args.kind) {
      SalesProfileKind.customer => l10n.crmCustomer,
      SalesProfileKind.salesPerson => l10n.salesPerson,
      SalesProfileKind.salesTeam => l10n.salesTeams,
    };

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: isDark
              ? scheme.surface.withValues(alpha: 0.92)
              : Colors.white.withValues(alpha: 0.95),
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.arrow_back_rounded, color: scheme.onSurface),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.secondary,
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? scheme.surfaceContainerHigh : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor:
                        AppColors.secondary.withValues(alpha: 0.12),
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    args.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: isDark ? scheme.onSurface : AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      typeLabel.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                  if (args.subtitle != null && args.subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      args.subtitle!,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    money.format(args.amount),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.secondary,
                    ),
                  ),
                  Text(
                    l10n.totalSales,
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _InfoCard(
              title: l10n.overview,
              rows: [
                if (args.rank != null)
                  _InfoRow(label: l10n.rank, value: '#${args.rank}'),
                _InfoRow(label: l10n.profileName, value: args.name),
                _InfoRow(label: l10n.totalSales, value: money.format(args.amount)),
                if (args.subtitle != null && args.subtitle!.isNotEmpty)
                  _InfoRow(
                    label: args.kind == SalesProfileKind.customer
                        ? l10n.tier
                        : l10n.category,
                    value: args.subtitle!,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.rows});

  final String title;
  final List<_InfoRow> rows;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    rows[i].label,
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    rows[i].value,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;
}
