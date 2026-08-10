import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/settings/app_settings_cubit.dart';
import 'package:giroz_erp/core/settings/app_settings_state.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/core/theme/app_ui.dart';
import 'package:giroz_erp/features/profile/presentation/pages/profile_page.dart';
import 'package:giroz_erp/features/settings/cubit/preferences_cubit.dart';
import 'package:giroz_erp/features/settings/cubit/preferences_state.dart';
import 'package:giroz_erp/features/settings/domain/favorite_dashboard_type.dart';
import 'package:giroz_erp/features/settings/presentation/widgets/favorite_dashboard_settings_card.dart';
import 'package:giroz_erp/features/settings/presentation/widgets/settings_preference_tile.dart';
import 'package:giroz_erp/features/settings/presentation/widgets/settings_profile_header_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

const _blue = AppColors.secondary;

class SettingsBody extends StatelessWidget {
  const SettingsBody({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: AppUi.pageInsets,
      children: [
        SettingsProfileHeaderCard(
          onTap: () {
            Navigator.of(context).push(
              AppPageRoute<void>(builder: (_) => const ProfilePage()),
            );
          },
        ),
        const SizedBox(height: 16),
        BlocBuilder<AppSettingsCubit, AppSettingsState>(
          builder: (context, settings) {
            final themeLabel = switch (settings.themeMode) {
              ThemeMode.dark => l10n.darkMode,
              ThemeMode.light => l10n.lightMode,
              ThemeMode.system => l10n.systemMode,
            };
            final languageLabel =
                settings.locale.languageCode == 'ar' ? l10n.arabic : l10n.english;

            return Row(
              children: [
                Expanded(
                  child: SettingsPreferenceTile(
                    icon: settings.themeMode == ThemeMode.dark
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    title: l10n.appMode,
                    subtitle: themeLabel,
                    trailing: Icons.chevron_right,
                    onTap: () => _showThemePicker(context, settings.themeMode),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SettingsPreferenceTile(
                    icon: Icons.language,
                    title: l10n.language,
                    subtitle: languageLabel,
                    trailing: Icons.keyboard_arrow_down,
                    onTap: () => _showLanguagePicker(
                      context,
                      settings.locale.languageCode,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        Container(
          padding: AppUi.cardPadding,
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: const FavoriteDashboardSettingsCard(),
        ),
        const SizedBox(height: 20),
        Container(
          padding: AppUi.cardPadding,
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.bolt_outlined, color: _blue, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    l10n.quickActions,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              BlocBuilder<PreferencesCubit, PreferencesState>(
                builder: (context, prefs) {
                  final cubit = context.read<PreferencesCubit>();
                  final items = [
                    (
                      QuickActionType.newLead,
                      l10n.newLead,
                      l10n.newLeadSubtitle,
                      Icons.person_add_alt_1_outlined,
                    ),
                    (
                      QuickActionType.newTask,
                      l10n.newTask,
                      l10n.newTaskSubtitle,
                      Icons.add_task_outlined,
                    ),
                    (
                      QuickActionType.payroll,
                      l10n.payrollAction,
                      l10n.payrollSubtitle,
                      Icons.credit_card_outlined,
                    ),
                    (
                      QuickActionType.generateReport,
                      l10n.generateReport,
                      l10n.generateReportSubtitle,
                      Icons.description_outlined,
                    ),
                  ];

                  return Column(
                    children: items.map((item) {
                      final checked =
                          prefs.enabledQuickActions.contains(item.$1);
                      return InkWell(
                        onTap: () => cubit.toggleQuickAction(item.$1),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: checked
                                      ? _blue.withValues(alpha: 0.1)
                                      : scheme.surfaceContainerHighest
                                          .withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  item.$4,
                                  color: checked
                                      ? _blue
                                      : scheme.onSurfaceVariant,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.$2,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      item.$3,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: checked ? _blue : Colors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: checked
                                        ? _blue
                                        : scheme.outlineVariant,
                                    width: 2,
                                  ),
                                ),
                                child: checked
                                    ? const Icon(
                                        Icons.check,
                                        size: 16,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Future<void> _showThemePicker(BuildContext context, ThemeMode current) async {
  final l10n = AppLocalizations.of(context);
  final cubit = context.read<AppSettingsCubit>();
  final selected = await showModalBottomSheet<ThemeMode>(
    context: context,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(l10n.lightMode),
              trailing: current == ThemeMode.light
                  ? const Icon(Icons.check, color: _blue)
                  : null,
              onTap: () => Navigator.pop(context, ThemeMode.light),
            ),
            ListTile(
              title: Text(l10n.darkMode),
              trailing: current == ThemeMode.dark
                  ? const Icon(Icons.check, color: _blue)
                  : null,
              onTap: () => Navigator.pop(context, ThemeMode.dark),
            ),
            ListTile(
              title: Text(l10n.systemMode),
              trailing: current == ThemeMode.system
                  ? const Icon(Icons.check, color: _blue)
                  : null,
              onTap: () => Navigator.pop(context, ThemeMode.system),
            ),
          ],
        ),
      );
    },
  );
  if (selected != null) await cubit.setThemeMode(selected);
}

Future<void> _showLanguagePicker(BuildContext context, String current) async {
  final l10n = AppLocalizations.of(context);
  final cubit = context.read<AppSettingsCubit>();
  final selected = await showModalBottomSheet<String>(
    context: context,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(l10n.english),
              trailing: current == 'en'
                  ? const Icon(Icons.check, color: _blue)
                  : null,
              onTap: () => Navigator.pop(context, 'en'),
            ),
            ListTile(
              title: Text(l10n.arabic),
              trailing: current == 'ar'
                  ? const Icon(Icons.check, color: _blue)
                  : null,
              onTap: () => Navigator.pop(context, 'ar'),
            ),
          ],
        ),
      );
    },
  );
  if (selected != null) await cubit.setLocale(Locale(selected));
}
