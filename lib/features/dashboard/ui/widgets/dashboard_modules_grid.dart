import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_state.dart';
import 'package:giroz_erp/features/dashboard/data/models/dashboard_home_module.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/dashboard_modules_empty.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class DashboardModulesGrid extends StatelessWidget {
  const DashboardModulesGrid({super.key, required this.onOpenModule});

  final ValueChanged<int> onOpenModule;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<CompanyConfigCubit, CompanyConfigState>(
      buildWhen: (prev, next) => prev.modules != next.modules,
      builder: (context, config) {
        return BlocBuilder<ClaimsCubit, ClaimsState>(
          builder: (context, claims) {
            final modules = [
              for (final module in DashboardHomeModule.all)
                if (module.isEnabled(config.modules, claims)) module,
            ];

            if (modules.isEmpty) {
              return const DashboardModulesEmpty();
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              clipBehavior: Clip.none,
              itemCount: modules.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.15,
              ),
              itemBuilder: (context, index) {
                final module = modules[index];
                return DashboardModuleCard(
                  label: module.gridLabel(l10n),
                  icon: module.icon,
                  color: module.accent,
                  onTap: () => onOpenModule(module.navIndex),
                );
              },
            );
          },
        );
      },
    );
  }
}

class DashboardModuleCard extends StatelessWidget {
  const DashboardModuleCard({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.08),
            blurRadius: 16,
            spreadRadius: 0,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.12 : 0.03),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: isDark ? scheme.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.2 : 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      height: 1.1,
                      letterSpacing: -0.2,
                      color: scheme.onSurface,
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
