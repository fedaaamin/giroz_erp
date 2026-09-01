import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_cubit.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_state.dart';
import 'package:giroz_erp/features/crm/presentation/pages/crm_deleted_leads_page.dart';
import 'package:giroz_erp/features/crm/presentation/pages/crm_feedback_page.dart';
import 'package:giroz_erp/features/crm/presentation/pages/crm_leads_page.dart';
import 'package:giroz_erp/features/crm/presentation/pages/crm_tickets_page.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/dashboard/crm_analytics_body.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/dashboard/crm_analytics_top_bar.dart';
import 'package:giroz_erp/features/crm/presentation/widgets/desgin/crm_bottom_nav.dart';
import 'package:giroz_erp/features/dashboard/domain/entities/module_deep_link.dart';
import 'package:giroz_erp/features/profile/presentation/pages/profile_page.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmAnalyticsPage extends StatelessWidget {
  const CrmAnalyticsPage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = sl<CrmCubit>()
          ..load()
          ..loadLeads();
        final tab = ModuleDeepLink.consumeCrm();
        if (tab != 0) cubit.setBottomNavIndex(tab);
        return cubit;
      },
      child: _CrmAnalyticsView(onBack: onBack),
    );
  }
}

class _CrmAnalyticsView extends StatelessWidget {
  const _CrmAnalyticsView({this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<CrmCubit, CrmState>(
      builder: (context, state) {
        final index = state.bottomNavIndex;

        return AppScaffoldBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: IndexedStack(
              index: index.clamp(0, 4),
              children: [
                Column(
                  children: [
                    CrmAnalyticsTopBar(
                      onHome: onBack,
                      onNotifications: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.notifications)),
                        );
                      },
                      onAvatar: () {
                        Navigator.of(context).push(
                          AppPageRoute<void>(
                            builder: (_) => const ProfilePage(),
                          ),
                        );
                      },
                    ),
                    Expanded(child: CrmAnalyticsBody(state: state)),
                  ],
                ),
                CrmLeadsPage(
                  key: const ValueKey('crm-leads'),
                  onHome: onBack,
                ),
                CrmDeletedLeadsPage(
                  key: const ValueKey('crm-deleted-leads'),
                  onHome: onBack,
                  onBackToCrm: () =>
                      context.read<CrmCubit>().setBottomNavIndex(1),
                ),
                CrmTicketsPage(
                  key: const ValueKey('crm-tickets'),
                  onHome: onBack,
                  onBackToCrm: () =>
                      context.read<CrmCubit>().setBottomNavIndex(1),
                ),
                CrmFeedbackPage(
                  key: const ValueKey('crm-feedback'),
                  onHome: onBack,
                  onBackToCrm: () =>
                      context.read<CrmCubit>().setBottomNavIndex(1),
                ),
              ],
            ),
            bottomNavigationBar: CrmBottomNav(
              index: index,
              onChanged: context.read<CrmCubit>().setBottomNavIndex,
            ),
          ),
        );
      },
    );
  }
}
