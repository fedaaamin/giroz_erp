import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/day_overview_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/new_customer_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/settlement_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/manager_view/assign_task_page.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/more/more_demo_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/more/more_help_tile.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/more/more_link_tile.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/more/more_sync_card.dart';
import 'package:url_launcher/url_launcher.dart';

/// Profile, settings, sync, shortcuts and demo toggles (field_force More).
class MorePage extends StatelessWidget {
  const MorePage({super.key});

  Future<void> _syncData(BuildContext context, TrackerL10n l10n) async {
    final cubit = context.read<TrackerSessionCubit>();
    await cubit.syncToday();
    if (!context.mounted || cubit.state.error != null) return;
    context.showOk(l10n.lastSynced);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final session = context.watch<TrackerSessionCubit>().state;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const SizedBox(height: 16),
        MoreSyncCard(
          l10n: l10n,
          syncedAt: session.master?.syncedAt,
          busy: session.busy,
          onSync: () => _syncData(context, l10n),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: MoreHelpTile(
                icon: Icons.help_outline,
                label: l10n.helpCenter,
                onTap: () => context.showOk(l10n.helpSoon),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MoreHelpTile(
                icon: Icons.headset_mic_outlined,
                label: l10n.contactSupervisor,
                onTap: () => launchUrl(Uri.parse('tel:01033334444')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        MoreLinkTile(
          icon: Icons.add_task_rounded,
          title: l10n.addTaskForMyself,
          onTap: () => TrackerNavigator.push(
            context,
            const AssignTaskPage(selfAssign: true),
          ),
        ),
        const SizedBox(height: 8),
        MoreLinkTile(
          icon: Icons.person_add_alt_1,
          title: l10n.addNewCustomer,
          onTap: () => TrackerNavigator.push(context, const NewCustomerPage()),
        ),
        const SizedBox(height: 8),
        MoreLinkTile(
          icon: Icons.today_outlined,
          title: l10n.day,
          onTap: () => TrackerNavigator.push(context, const DayOverviewPage()),
        ),
        const SizedBox(height: 8),
        MoreLinkTile(
          icon: Icons.event_available,
          title: l10n.settlement,
          onTap: () => TrackerNavigator.push(context, const SettlementPage()),
        ),
        const SizedBox(height: 16),
        const MoreDemoCard(),
        const SizedBox(height: 8),
      ],
    );
  }
}
