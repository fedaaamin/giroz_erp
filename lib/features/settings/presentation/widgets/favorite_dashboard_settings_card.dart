import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/widget_menu_bottom_sheet.dart';
import 'package:giroz_erp/features/settings/presentation/cubits/preferences_cubit.dart';
import 'package:giroz_erp/features/settings/presentation/cubits/preferences_state.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class FavoriteDashboardSettingsCard extends StatelessWidget {
  const FavoriteDashboardSettingsCard({super.key});

  Future<void> _openMenu(BuildContext context) async {
    final cubit = context.read<PreferencesCubit>();
    await showWidgetMenuBottomSheet(
      context: context,
      initialSelected: cubit.state.favoriteWidgets,
      onSave: cubit.setFavoriteWidgets,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<PreferencesCubit, PreferencesState>(
      buildWhen: (prev, next) => prev.favoriteWidgets != next.favoriteWidgets,
      builder: (context, prefs) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.dashboard_customize_outlined,
                  color: scheme.primary,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.favoriteDashboard,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.favoriteWidgetsHint,
              style: TextStyle(
                fontSize: 12,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (prefs.favoriteWidgets.isEmpty)
              Text(
                l10n.favoriteWidgetsEmpty,
                style: TextStyle(color: scheme.onSurfaceVariant),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: prefs.favoriteWidgets.map((type) {
                  return Chip(
                    label: Text(favoriteWidgetLabel(context, type)),
                    labelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    backgroundColor: AppColors.secondary.withValues(alpha: 0.1),
                    side: BorderSide(
                      color: AppColors.secondary.withValues(alpha: 0.25),
                    ),
                    visualDensity: VisualDensity.compact,
                  );
                }).toList(),
              ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _openMenu(context),
                icon: const Icon(Icons.widgets_outlined, size: 18),
                label: Text(l10n.openWidgetMenu),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.secondary,
                  side: const BorderSide(color: AppColors.secondary),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
