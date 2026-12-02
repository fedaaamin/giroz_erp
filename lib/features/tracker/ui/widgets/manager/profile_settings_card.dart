import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/settings/logic/cubit/app_settings_cubit.dart';
import 'package:giroz_erp/features/settings/logic/cubit/app_settings_state.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/profile_notifications_switch.dart';

/// Language and dark mode switches (shared app settings).
class ProfileSettingsCard extends StatelessWidget {
  const ProfileSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return BlocBuilder<AppSettingsCubit, AppSettingsState>(
      builder: (context, settings) {
        return ManagerCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.settings_outlined,
                      color: TrackerColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.appSettings,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: TrackerColors.text,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ListTile(
                title: Text(l10n.language),
                trailing: Text(settings.isRtl ? l10n.arabic : l10n.english),
                onTap: () => context.read<AppSettingsCubit>().toggleLocale(),
              ),
              SwitchListTile(
                title: Text(l10n.darkMode),
                value: settings.themeMode == ThemeMode.dark,
                onChanged: (_) =>
                    context.read<AppSettingsCubit>().toggleTheme(),
              ),
              const ProfileNotificationsSwitch(),
            ],
          ),
        );
      },
    );
  }
}
