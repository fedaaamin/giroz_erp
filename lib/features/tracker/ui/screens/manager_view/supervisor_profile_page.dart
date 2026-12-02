import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/features/profile/ui/widgets/profile_logout.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_empty_state.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_notification_bell.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/profile_header_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/profile_info_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/more/more_demo_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/profile_settings_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_nested_scaffold.dart';

/// Supervisor account info, app settings and logout.
class SupervisorProfilePage extends StatelessWidget {
  const SupervisorProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final authState = context.watch<AuthCubit>().state;
    return TrackerNestedScaffold(
      title: l10n.profile,
      actions: const [ManagerNotificationBell()],
      body: authState is AuthSuccess
          ? ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                ProfileHeaderCard(
                  displayName: authState.user.displayName,
                  roleLabel: l10n.supervisor,
                ),
                const SizedBox(height: 12),
                ProfileInfoCard(user: authState.user),
                const SizedBox(height: 16),
                const ProfileSettingsCard(),
                const SizedBox(height: 16),
                const MoreDemoCard(),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.logout,
                    color: TrackerColors.danger,
                  ),
                  title: Text(
                    l10n.logout,
                    style: const TextStyle(
                      color: TrackerColors.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: () => confirmProfileLogout(context),
                ),
              ],
            )
          : ManagerEmptyState(
              icon: Icons.person_off_outlined,
              title: l10n.noProfileData,
            ),
    );
  }
}
