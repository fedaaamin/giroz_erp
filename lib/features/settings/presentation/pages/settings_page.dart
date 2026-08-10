import 'package:flutter/material.dart';
import 'package:giroz_erp/core/presentation/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/settings/presentation/widgets/settings_body.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const _blue = AppColors.secondary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.settings),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: _blue.withValues(alpha: 0.12),
                child: const Icon(Icons.person, size: 18, color: _blue),
              ),
            ),
          ],
        ),
        body: const SettingsBody(),
      ),
    );
  }
}
